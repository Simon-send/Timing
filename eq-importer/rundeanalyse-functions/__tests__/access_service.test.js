"use strict";

const {
  AccessError,
  RundeanalyseAccessService,
  codeIdFor,
  dateKeyFor,
  normaliseCode,
} = require("../access_service");

const NOW_MS = Date.UTC(2026, 8, 9, 12, 0, 0);
const PEPPER = "test-code-pepper-with-at-least-thirty-two-characters";
const DAY_MS = 24 * 60 * 60 * 1000;

function clone(value) {
  return value === undefined ? undefined : JSON.parse(JSON.stringify(value));
}

class FakeDocumentSnapshot {
  constructor(ref, data) {
    this.id = ref.id;
    this.ref = ref;
    this.exists = data !== undefined;
    this._data = clone(data);
  }

  data() {
    return clone(this._data);
  }
}

class FakeDocumentReference {
  constructor(database, path) {
    this.database = database;
    this.path = path;
    this.id = path.split("/").at(-1);
  }

  get() {
    return Promise.resolve(new FakeDocumentSnapshot(this, this.database.documents.get(this.path)));
  }

  set(data, options) {
    this.database.set(this, data, options);
    return Promise.resolve();
  }
}

class FakeCollectionReference {
  constructor(database, path, order, limitValue, filters = [], cursor) {
    this.database = database;
    this.path = path;
    this.order = order;
    this.limitValue = limitValue;
    this.filters = filters;
    this.cursor = cursor;
  }

  doc(id) {
    return new FakeDocumentReference(this.database, `${this.path}/${id}`);
  }

  orderBy(field, direction) {
    return new FakeCollectionReference(this.database, this.path, {field, direction}, this.limitValue, this.filters, this.cursor);
  }

  limit(value) {
    return new FakeCollectionReference(this.database, this.path, this.order, value, this.filters, this.cursor);
  }

  where(field, operator, value) {
    return new FakeCollectionReference(this.database, this.path, this.order, this.limitValue,
      [...this.filters, {field, operator, value}], this.cursor);
  }

  startAfter(snapshot) {
    return new FakeCollectionReference(this.database, this.path, this.order, this.limitValue, this.filters, snapshot);
  }

  get() {
    const prefix = `${this.path}/`;
    let documents = [...this.database.documents.entries()]
      .filter(([path]) => path.startsWith(prefix) && !path.slice(prefix.length).includes("/"))
      .map(([path, data]) => new FakeDocumentSnapshot(
        new FakeDocumentReference(this.database, path),
        data,
      ));
    if (this.order) {
      const {field, direction} = this.order;
      const multiplier = direction === "desc" ? -1 : 1;
      documents = documents.sort((left, right) => {
        const leftValue = left.data()[field] || 0;
        const rightValue = right.data()[field] || 0;
        return leftValue === rightValue ? left.id.localeCompare(right.id) * multiplier : (leftValue < rightValue ? -1 : 1) * multiplier;
      });
    }
    if (this.cursor) documents = documents.slice(documents.findIndex((doc) => doc.id === this.cursor.id) + 1);
    documents = documents.filter((doc) => this.filters.every(({field, operator, value}) => {
      const actual = doc.data()[field];
      if (operator === "==") return actual === value;
      if (operator === ">=") return actual >= value;
      if (operator === "<=") return actual <= value;
      if (operator === "<") return actual < value;
      throw new Error(`Unsupported operator: ${operator}`);
    }));
    if (this.limitValue != null) documents = documents.slice(0, this.limitValue);
    return Promise.resolve({docs: documents});
  }
}

class FakeFirestore {
  constructor(seed = {}) {
    this.documents = new Map(Object.entries(clone(seed)));
  }

  collection(name) {
    return new FakeCollectionReference(this, name);
  }

  getAll(...references) {
    return Promise.all(references.map((reference) => reference.get()));
  }

  runTransaction(callback) {
    const transaction = {
      get: (reference) => reference.get(),
      set: (reference, data, options) => {
        this.set(reference, data, options);
      },
    };
    return callback(transaction);
  }

  set(reference, data, options) {
    const previous = this.documents.get(reference.path) || {};
    const next = options && options.merge ? Object.assign({}, previous, clone(data)) : clone(data);
    this.documents.set(reference.path, next);
  }

  data(path) {
    return clone(this.documents.get(path));
  }
}

function verifiedRequest(uid = "athlete-1", data = {}, token = {}) {
  return {
    auth: {
      uid,
      token: Object.assign({
        email: `${uid}@example.com`,
        email_verified: true,
        firebase: {sign_in_provider: "google.com"},
      }, token),
    },
    data,
  };
}

function adminRequest(data = {}) {
  return verifiedRequest("admin-1", data, {rundeanalyseAdmin: true});
}

function makeService(seed = {}, authOverrides = {}) {
  const db = new FakeFirestore(seed);
  const auth = Object.assign({
    getUser: jest.fn(async (uid) => ({
      uid,
      email: `${uid}@example.com`,
      displayName: "Example athlete",
    })),
    getUserByEmail: jest.fn(async (email) => ({
      uid: "target-1",
      email,
      displayName: "Target athlete",
    })),
  }, authOverrides);
  return {
    db,
    auth,
    service: new RundeanalyseAccessService({
      db,
      auth,
      codePepper: PEPPER,
      nowMs: () => NOW_MS,
    }),
  };
}

function codeDocumentPath(code) {
  return `rundeanalyseCodes/${codeIdFor(normaliseCode(code), PEPPER)}`;
}

describe("RundeanalyseAccessService", () => {
  test("deletion barrier prevents account re-enrollment and quota writes", async () => {
    const {db, service} = makeService({"rundeanalyseAccountDeletions/athlete-1": {status: "deleting"}});
    const request = verifiedRequest("athlete-1", {idempotencyKey: "deletion-test-0001"});
    await expect(service.getAccessStatus(request)).rejects.toMatchObject({code: "failed-precondition"});
    await expect(service.consumeAnalysis(request)).rejects.toMatchObject({code: "failed-precondition"});
    expect(db.documents.has("rundeanalyseUsers/athlete-1")).toBe(false);
    expect([...db.documents.keys()].filter((path) => path.startsWith("rundeanalyseUsage/"))).toHaveLength(0);
  });

  test("history finds older filtered rows and paginates equal timestamps without losses", async () => {
    const seed = {};
    for (let i = 0; i < 1200; i++) {
      seed[`rundeanalyseUsage/new-${i}`] = {createdAtMs: NOW_MS + i, uid: "other"};
    }
    for (const id of ["a", "b", "c"]) {
      seed[`rundeanalyseUsage/${id}`] = {createdAtMs: NOW_MS - 100, uid: "target", source: "free"};
    }
    const {service} = makeService(seed);
    const first = await service.getAdminUsage(adminRequest({filterType: "user", filterId: "target", limit: 2}));
    expect(first.entries.map((row) => row.id)).toEqual(["c", "b"]);
    const second = await service.getAdminUsage(adminRequest({filterType: "user", filterId: "target", limit: 2, cursorId: first.nextCursorId}));
    expect(second.entries.map((row) => row.id)).toEqual(["a"]);
    expect(second.nextCursorId).toBeNull();
  });
  test("starts a permanent allowance on first Rundeanalyse status and consumes exactly once", async () => {
    const {db, service} = makeService();
    const status = await service.getAccessStatus(verifiedRequest());

    expect(status).toMatchObject({
      signedIn: true,
      isAdmin: false,
      access: {
        freeAnalysisLimit: 15,
        freeRemainingAnalyses: 15,
        freePeriodStartsAtMs: NOW_MS,
      },
    });
    expect(db.data("rundeanalyseUsers/athlete-1").freePeriodStartedAtMs).toBe(NOW_MS);

    const request = verifiedRequest("athlete-1", {idempotencyKey: "free-analysis-0001"});
    const first = await service.consumeAnalysis(request);
    const replay = await service.consumeAnalysis(request);

    expect(first).toEqual(replay);
    expect(first).toMatchObject({allowed: true, access: {source: "free"}});
    expect(db.data("rundeanalyseUsers/athlete-1").freeAnalysesUsed).toBe(1);
    expect(db.data("rundeanalyseStats/overview").totalAnalyses).toBe(1);
    expect([...db.documents.keys()].filter((path) => path.startsWith("rundeanalyseUsage/"))).toHaveLength(1);
  });

  test.each([[4, 11, true], [15, 0, false], [20, 0, false]])(
    "expired starter account with %i spent retains %i credits without a reset",
    async (used, remaining, allowed) => {
      const {db, service} = makeService({
        "rundeanalyseConfig/default": {freeAnalysisLimit: 15, freePeriodDays: 1},
        "rundeanalyseUsers/athlete-1": {freePeriodStartedAtMs: NOW_MS - 400 * DAY_MS, freeAnalysesUsed: used},
      });
      const status = await service.getAccessStatus(verifiedRequest());
      expect(status.access).toMatchObject({freeRemainingAnalyses: remaining, freeAllowanceExpires: false, freePeriodEndsAtMs: null});
      const request = verifiedRequest("athlete-1", {idempotencyKey: "expired-starter-0001", useFreeAllowance: true});
      const result = await service.consumeAnalysis(request);
      expect(result.allowed).toBe(allowed);
      if (allowed) expect(await service.consumeAnalysis(request)).toEqual(result);
      expect(db.data("rundeanalyseUsers/athlete-1").freeAnalysesUsed).toBe(used + (allowed ? 1 : 0));
    },
  );

  test("changing the global limit preserves usage and clamps the remaining balance", async () => {
    const {db, service} = makeService({"rundeanalyseUsers/athlete-1": {freeAnalysesUsed: 9}});
    await service.setConfig(adminRequest({freeAnalysisLimit: 7, reason: "Lower global starter limit"}));
    expect((await service.getAccessStatus(verifiedRequest())).access.freeRemainingAnalyses).toBe(0);
    await service.setConfig(adminRequest({freeAnalysisLimit: 20, freePeriodDays: 0, reason: "Increase global starter limit"}));
    expect((await service.getAccessStatus(verifiedRequest())).access).toMatchObject({freeRemainingAnalyses: 11, freeAllowanceExpires: false});
    expect(db.data("rundeanalyseUsers/athlete-1").freeAnalysesUsed).toBe(9);
  });

  test("self-chosen code labels share one pool and canonical collisions are rejected", async () => {
    const {db, service} = makeService();
    const raw = "KLUBB-2026";
    const created = await service.createCode(adminRequest({code: raw, label: raw, credits: 2, reason: "Shared club code"}));
    expect(created).toMatchObject({code: raw, label: raw});
    await expect(service.createCode(adminRequest({code: "klubb2026", label: "klubb2026", credits: 2, reason: "Duplicate"})))
      .rejects.toMatchObject({code: "already-exists"});
    const first = verifiedRequest("athlete-1", {idempotencyKey: "custom-code-first-01", code: "klubb2026"});
    const result = await service.consumeAnalysis(first);
    expect(await service.consumeAnalysis(first)).toEqual(result);
    expect((await service.consumeAnalysis(verifiedRequest("athlete-2", {idempotencyKey: "custom-code-second-01", code: raw}))).allowed).toBe(true);
    expect((await service.consumeAnalysis(verifiedRequest("athlete-3", {idempotencyKey: "custom-code-third-01", code: raw}))).allowed).toBe(false);
    expect(db.data(codeDocumentPath(raw)).remainingAnalyses).toBe(0);
  });

  test("uses a matching event for a guest and persists no candidate coordinates", async () => {
    const {db, service} = makeService({
      "rundeanalyseEvents/race-1": {
        name: "Høstløpet",
        startAtMs: NOW_MS - 1000,
        endAtMs: NOW_MS + 1000,
        goalLatitude: 63.4305,
        goalLongitude: 10.3951,
        radiusMeters: 50,
        active: true,
      },
    });

    const result = await service.consumeAnalysis({
      data: {
        idempotencyKey: "event-analysis-0001",
        eventCandidate: {
          eventId: "race-1",
          capturedAtMs: NOW_MS,
          latitude: 63.43054321,
          longitude: 10.3951,
        },
      },
    });

    expect(result).toMatchObject({
      allowed: true,
      access: {source: "event", eventId: "race-1", eventName: "Høstløpet"},
    });
    expect(db.data("rundeanalyseUsage/usage_event-analysis-0001")).toEqual(expect.objectContaining({
      eventId: "race-1",
      source: "event",
    }));
    expect(JSON.stringify(Object.fromEntries(db.documents))).not.toContain("63.43054321");
  });

  test("rejects an idempotency replay whose event proof differs", async () => {
    const {service} = makeService({
      "rundeanalyseEvents/race-replay": {
        name: "Replay test",
        startAtMs: NOW_MS - 1000,
        endAtMs: NOW_MS + 1000,
        goalLatitude: 63.4305,
        goalLongitude: 10.3951,
        radiusMeters: 50,
        active: true,
      },
    });
    const idempotencyKey = "event-replay-proof-0001";
    await service.consumeAnalysis({
      data: {
        idempotencyKey,
        eventCandidate: {
          eventId: "race-replay",
          capturedAtMs: NOW_MS,
          latitude: 63.4305,
          longitude: 10.3951,
        },
      },
    });

    await expect(service.consumeAnalysis({
      data: {
        idempotencyKey,
        eventCandidate: {
          eventId: "race-replay",
          capturedAtMs: NOW_MS - 1,
          latitude: 63.4305,
          longitude: 10.3951,
        },
      },
    })).rejects.toMatchObject({code: "already-exists"});
  });

  test("keeps an active past arrangement available for a later GPX import", async () => {
    const {service} = makeService({
      "rundeanalyseEvents/race-previous": {
        name: "Forrige løp",
        startAtMs: NOW_MS - 10 * DAY_MS,
        endAtMs: NOW_MS - 9 * DAY_MS,
        goalLatitude: 63.4305,
        goalLongitude: 10.3951,
        radiusMeters: 50,
        active: true,
      },
    });

    const status = await service.getAccessStatus({data: {}});

    expect(status.availableEvents).toEqual([
      expect.objectContaining({id: "race-previous", name: "Forrige løp"}),
    ]);
  });

  test("annual access wins before an explicitly entered code", async () => {
    const code = "RA-ANNUAL-TEST-001";
    const codePath = codeDocumentPath(code);
    const {db, service} = makeService({
      "rundeanalyseUsers/athlete-1": {
        freePeriodStartedAtMs: NOW_MS,
        freeAnalysesUsed: 0,
        annualAccessUntilMs: NOW_MS + 1000,
      },
      [codePath]: {
        label: "Klubb",
        active: true,
        remainingAnalyses: 3,
        usedAnalyses: 0,
      },
    });

    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "annual-analysis-0001",
      code,
    }));

    expect(result).toMatchObject({allowed: true, access: {source: "annual"}});
    expect(db.data(codePath).remainingAnalyses).toBe(3);
  });

  test("verified Plus access is reported separately and consumes no credits", async () => {
    const code = "RA-PLUS-TEST-001";
    const codePath = codeDocumentPath(code);
    const userPath = "rundeanalyseUsers/athlete-1";
    const plusAccessUntilMs = NOW_MS + 1;
    const annualAccessUntilMs = NOW_MS - 1;
    const {db, service} = makeService({
      [userPath]: {plusAccessUntilMs, annualAccessUntilMs, freeAnalysesUsed: 1, bonusAnalysesRemaining: 2},
      [codePath]: {active: true, remainingAnalyses: 3},
    });

    const status = await service.getAccessStatus(verifiedRequest());
    expect(status.access).toMatchObject({plusAccessUntilMs, annualAccessUntilMs, annualActive: false});

    const idempotencyKey = "plus-analysis-0001";
    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {idempotencyKey, code}));
    expect(result.allowed).toBe(true);
    expect(result.access).toEqual({source: "annual"});
    expect(db.data(userPath)).toMatchObject({
      plusAccessUntilMs, annualAccessUntilMs, freeAnalysesUsed: 1, bonusAnalysesRemaining: 2,
      totalAnalyses: 1, usageBySource: {annual: 1},
    });
    expect(db.data(codePath).remainingAnalyses).toBe(3);
    expect(db.data(`rundeanalyseUsage/usage_${idempotencyKey}`)).toMatchObject({source: "annual"});
  });

  test.each([NOW_MS, NOW_MS - 1, null])("Plus expiry %s falls back to the free allowance", async (plusAccessUntilMs) => {
    const userPath = "rundeanalyseUsers/athlete-1";
    const {db, service} = makeService({[userPath]: {plusAccessUntilMs, freeAnalysesUsed: 1}});

    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {idempotencyKey: "plus-expired-0001"}));

    expect(result).toMatchObject({allowed: true, access: {source: "free"}});
    expect(db.data(userPath)).toMatchObject({plusAccessUntilMs, freeAnalysesUsed: 2});
  });

  test("a manual annual grant remains active with expired Plus access", async () => {
    const userPath = "rundeanalyseUsers/athlete-1";
    const plusAccessUntilMs = NOW_MS - 1;
    const annualAccessUntilMs = NOW_MS + DAY_MS;
    const {db, service} = makeService({[userPath]: {plusAccessUntilMs, freeAnalysesUsed: 15}});
    await service.grantAnnualAccess(adminRequest({uid: "athlete-1", accessUntilMs: annualAccessUntilMs, reason: "Test"}));

    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {idempotencyKey: "plus-manual-annual-0001"}));

    expect(result).toMatchObject({allowed: true, access: {source: "annual", annualAccessUntilMs}});
    expect(db.data(userPath)).toMatchObject({plusAccessUntilMs, annualAccessUntilMs, freeAnalysesUsed: 15});
  });

  test("a matching event takes precedence over Plus access", async () => {
    const userPath = "rundeanalyseUsers/athlete-1";
    const {db, service} = makeService({
      [userPath]: {plusAccessUntilMs: NOW_MS + DAY_MS, freeAnalysesUsed: 1},
      "rundeanalyseEvents/race-plus": {
        name: "Event",
        startAtMs: NOW_MS - 1000,
        endAtMs: NOW_MS + 1000,
        goalLatitude: 63,
        goalLongitude: 10,
        radiusMeters: 50,
        active: true,
      },
    });

    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "plus-event-0001",
      eventCandidate: {eventId: "race-plus", capturedAtMs: NOW_MS, latitude: 63, longitude: 10},
    }));

    expect(result).toMatchObject({allowed: true, access: {source: "event", eventId: "race-plus"}});
    expect(db.data(userPath)).toMatchObject({freeAnalysesUsed: 1, usageBySource: {event: 1, annual: 0}});
  });

  test("an unverified caller cannot read or use Plus access", async () => {
    const {service} = makeService({"rundeanalyseUsers/athlete-1": {plusAccessUntilMs: NOW_MS + DAY_MS}});
    const request = verifiedRequest("athlete-1", {idempotencyKey: "plus-unverified-0001"}, {email_verified: false});

    await expect(service.getAccessStatus(request)).resolves.toMatchObject({signedIn: false, access: null});
    await expect(service.consumeAnalysis(request)).resolves.toMatchObject({allowed: false, reason: "sign-in-or-code-required"});
  });

  test("an explicit code links to the account, while an unselected linked code prompts the user", async () => {
    const code = "RA-LINKED-TEST-001";
    const codePath = codeDocumentPath(code);
    const codeId = codePath.split("/")[1];
    const {db, service} = makeService({
      [codePath]: {
        label: "Klubbkode",
        active: true,
        remainingAnalyses: 3,
        usedAnalyses: 0,
        linkedUsersCount: 0,
      },
    });

    const explicit = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "linked-analysis-0001",
      code,
    }));
    expect(explicit).toMatchObject({
      allowed: true,
      access: {source: "code", codeId, remainingAnalyses: 2},
    });
    expect(db.data("rundeanalyseUsers/athlete-1").linkedCodeIds).toEqual([codeId]);
    expect(db.data(codePath).linkedUsersCount).toBe(1);

    const status = await service.getAccessStatus(verifiedRequest());
    expect(status.linkedCodes).toEqual([expect.objectContaining({id: codeId, remainingAnalyses: 2})]);

    const choose = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "linked-analysis-0002",
    }));
    expect(choose).toEqual(expect.objectContaining({
      allowed: false,
      reason: "CHOOSE_CODE",
      linkedCodes: [expect.objectContaining({id: codeId})],
    }));
    expect(db.data(codePath).remainingAnalyses).toBe(2);

    const free = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "linked-analysis-free-0004",
      useFreeAllowance: true,
    }));
    expect(free).toMatchObject({allowed: true, access: {source: "free"}});
    expect(db.data("rundeanalyseUsers/athlete-1").freeAnalysesUsed).toBe(1);

    const selected = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "linked-analysis-0005",
      linkedCodeId: codeId,
    }));
    expect(selected).toMatchObject({allowed: true, access: {source: "code", remainingAnalyses: 1}});
  });

  test("an invalid explicit code never falls through to the free allowance", async () => {
    const {db, service} = makeService();
    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "invalid-code-0001",
      code: "RA-MISSING-TEST-001",
    }));

    expect(result).toEqual({
      allowed: false,
      reason: "code-invalid",
      nextStep: "enter-a-different-code",
    });
    expect(db.data("rundeanalyseUsers/athlete-1")).toBeUndefined();
  });

  test("an opaque guest session can consume a code without retaining its raw value", async () => {
    const code = "RA-GUEST-SESSION-001";
    const codePath = codeDocumentPath(code);
    const token = "gYzR0BB7qD5SvM2yJ8NqH4LwK9xC6pVaT1eF3uIoZkQ";
    const {db, service} = makeService({
      [codePath]: {label: "Gjest", active: true, remainingAnalyses: 2, usedAnalyses: 0},
    });

    const codeId = codePath.split("/")[1];
    await service.createGuestSession({token, codeId});
    expect(await service.codeIdForGuestSession(token)).toBe(codeId);
    expect(JSON.stringify(Object.fromEntries(db.documents))).not.toContain(token);
    expect(JSON.stringify(Object.fromEntries(db.documents))).not.toContain(code);

    const result = await service.consumeAnalysis({
      guestSessionCodeId: await service.codeIdForGuestSession(token),
      data: {idempotencyKey: "guest-session-analysis-0001"},
    });
    expect(result).toMatchObject({allowed: true, access: {source: "code", codeId}});
    expect(db.data(codePath).remainingAnalyses).toBe(1);
  });

  test("a shared final code credit is consumed once", async () => {
    const code = "RA-FINAL-CREDIT-001";
    const codePath = codeDocumentPath(code);
    const {db, service} = makeService({
      [codePath]: {
        label: "One left",
        active: true,
        remainingAnalyses: 1,
        usedAnalyses: 0,
      },
    });

    const first = await service.consumeAnalysis({data: {idempotencyKey: "final-credit-0001", code}});
    const second = await service.consumeAnalysis({data: {idempotencyKey: "final-credit-0002", code}});

    expect(first.allowed).toBe(true);
    expect(second).toEqual({
      allowed: false,
      reason: "code-unavailable",
      nextStep: "enter-a-different-code",
    });
    expect(db.data(codePath)).toEqual(expect.objectContaining({remainingAnalyses: 0, usedAnalyses: 1}));
  });

  test("requires verified accounts to link a code and admins to change configuration", async () => {
    const code = "RA-VERIFY-TEST-001";
    const codePath = codeDocumentPath(code);
    const {db, service} = makeService({
      [codePath]: {label: "Test", active: true, remainingAnalyses: 1},
    });
    const anonymous = verifiedRequest("anonymous-1", {code}, {
      email_verified: false,
      firebase: {sign_in_provider: "anonymous"},
    });

    await expect(service.linkCode(anonymous)).rejects.toMatchObject({code: "failed-precondition"});
    const linked = await service.linkCode(verifiedRequest("athlete-1", {code}));
    expect(linked).toMatchObject({linked: true, alreadyLinked: false});
    expect(db.data("rundeanalyseUsers/athlete-1").linkedCodeIds).toHaveLength(1);
    await expect(service.setConfig(verifiedRequest("athlete-1", {freeAnalysisLimit: 8})))
      .rejects.toMatchObject({code: "permission-denied"});

    const result = await service.setConfig(adminRequest({freeAnalysisLimit: 8, freePeriodDays: 21, reason: "Test"}));
    expect(result).toEqual({config: {freeAnalysisLimit: 8, freePeriodDays: 21, freeAllowanceExpires: false, offerEnabled: true}});
  });

  test("creates protected code records and validates event management", async () => {
    const {db, service} = makeService();
    const code = "RA-PRIVATE-CODE-001";
    const created = await service.createCode(adminRequest({
      code,
      label: "Klubb",
      credits: 50,
      reason: "Test",
    }));

    expect(created).toMatchObject({code, initialAnalyses: 50, remainingAnalyses: 50});
    expect(JSON.stringify(db.data(`rundeanalyseCodes/${created.codeId}`))).not.toContain(code);

    await expect(service.upsertEvent(adminRequest({
      name: "Ugyldig",
      startAtMs: NOW_MS,
      endAtMs: NOW_MS,
      goalLatitude: 63,
      goalLongitude: 10,
      radiusMeters: 30,
      reason: "Test",
    }))).rejects.toMatchObject({code: "invalid-argument"});

    const event = await service.upsertEvent(adminRequest({
      eventId: "race-2",
      name: "Løpet",
      startAtMs: NOW_MS,
      endAtMs: NOW_MS + 1000,
      goalLatitude: 63,
      goalLongitude: 10,
      radiusMeters: 30,
      description: "Gratis analyse for deltakere.",
      reason: "Test",
    }));
    expect(event.event).toMatchObject({
      id: "race-2",
      active: true,
      usedAnalyses: 0,
      description: "Gratis analyse for deltakere.",
    });
    const publicStatus = await service.getAccessStatus({data: {}});
    expect(publicStatus.availableEvents).toEqual([
      expect.objectContaining({id: "race-2", description: "Gratis analyse for deltakere."}),
    ]);
  });

  test("grants annual access and returns an admin overview without raw code values", async () => {
    const {db, service} = makeService();
    const grant = await service.grantAnnualAccess(adminRequest({
      email: "target@example.com",
      accessUntilMs: NOW_MS + 365 * 24 * 60 * 60 * 1000,
      reason: "Test",
    }));
    expect(grant).toMatchObject({uid: "target-1", email: "target@example.com"});
    expect(db.data("rundeanalyseUsers/target-1").annualAccessUntilMs).toBe(grant.annualAccessUntilMs);

    await service.createCode(adminRequest({code: "RA-OVERVIEW-TEST-01", credits: 2, reason: "Test"}));
    const overview = await service.getAdminOverview(adminRequest({limit: 10}));

    expect(overview).toEqual(expect.objectContaining({
      config: expect.objectContaining({freeAnalysisLimit: 15, freePeriodDays: 35}),
      codes: [expect.objectContaining({remainingAnalyses: 2})],
      users: [expect.objectContaining({uid: "target-1"})],
    }));
    expect(JSON.stringify(overview)).not.toContain("RA-OVERVIEW-TEST-01");
  });

  test("uses personal bonus before codes and records a privacy-minimal usage audit", async () => {
    const {db, service} = makeService({
      "rundeanalyseUsers/athlete-1": {
        createdAtMs: NOW_MS,
        freePeriodStartedAtMs: NOW_MS,
        bonusAnalysesRemaining: 2,
      },
    });
    const result = await service.consumeAnalysis(verifiedRequest("athlete-1", {
      idempotencyKey: "bonus-analysis-0001",
    }));
    expect(result).toMatchObject({allowed: true, access: {source: "bonus"}});
    expect(db.data("rundeanalyseUsers/athlete-1").bonusAnalysesRemaining).toBe(1);
    const usage = db.data("rundeanalyseUsage/usage_bonus-analysis-0001");
    expect(usage).toMatchObject({source: "bonus", result: "approved", uid: "athlete-1"});
    expect(JSON.stringify(usage)).not.toContain("latitude");
    const page = await service.getAdminUsage(adminRequest({filterType: "user", filterId: "athlete-1"}));
    expect(page.entries).toEqual([expect.objectContaining({userLabel: "athlete-1@example.com", source: "bonus"})]);
  });

  test("updates a code and records the administrator reason", async () => {
    const {db, service} = makeService();
    const created = await service.createCode(adminRequest({code: "RA-UPDATE-TEST-01", credits: 3, reason: "Test"}));
    const updated = await service.updateCode(adminRequest({
      codeId: created.codeId,
      creditsDelta: 4,
      active: false,
      reason: "Supportsak 42",
    }));
    expect(updated).toMatchObject({remainingAnalyses: 7, active: false});
    const audit = [...db.documents.entries()].find(([path]) => path.startsWith("rundeanalyseAdminAudit/code_updated_"));
    expect(audit[1]).toMatchObject({action: "code-updated", reason: "Supportsak 42"});
  });

  test("uses a keyed HMAC identifier rather than a plain SHA code hash", () => {
    const normalized = normaliseCode("RA-SECRET-123456");
    expect(codeIdFor(normalized, PEPPER)).not.toEqual(codeIdFor(normalized, `${PEPPER}-other`));
    expect(() => codeIdFor(normalized, "short")).toThrow(AccessError);
  });

  test("uses the Norwegian calendar date for dashboard day statistics", () => {
    expect(dateKeyFor(Date.UTC(2026, 0, 1, 23, 30))).toBe("2026-01-02");
  });
});

describe("beta programme", () => {
  const path = "rundeanalyseUsers/athlete-1";
  const target = {uid: "athlete-1", displayName: "Åse Ski", email: "test@example.org", emailVerified: true};
  const directory = {
    getUser: async () => target,
    getUsers: async (ids) => ({users: ids.some(({uid, email}) => uid === target.uid || email === target.email) ? [target] : []}),
  };
  test("only admins can search existing accounts and manage membership", async () => {
    const {service, db} = makeService({[path]: {}}, directory);
    await expect(service.searchBetaUsers(verifiedRequest())).rejects.toMatchObject({code: "permission-denied"});
    await expect(service.setBetaMembership(verifiedRequest(target.uid, {uid: target.uid, active: true})))
      .rejects.toMatchObject({code: "permission-denied"});
    for (const query of ["åSE", "TEST@EXAMPLE", "TEST@EXAMPLE.O", "EST@EXAMPLE.ORG", "TEST@EXAMPLE.ORG"]) {
      expect((await service.searchBetaUsers(adminRequest({query}))).items).toMatchObject([{uid: target.uid, active: false}]);
    }
    expect((await service.searchBetaUsers(adminRequest())).items).toEqual([]);
    db.documents.set("rundeanalyseAccountDeletions/athlete-1", {status: "deleting"});
    await expect(service.setBetaMembership(adminRequest({uid: target.uid, active: true})))
      .rejects.toMatchObject({code: "failed-precondition"});
  });

  test("full email lookup excludes other products and unverified accounts", async () => {
    const request = adminRequest({query: target.email});
    const other = makeService({}, directory);
    expect((await other.service.searchBetaUsers(request)).items).toEqual([]);
    const unverified = {...target, emailVerified: false};
    const {service} = makeService({[path]: {}}, {
      getUsers: async () => ({users: [unverified]}),
      getUser: async () => unverified,
    });
    expect((await service.searchBetaUsers(request)).items).toEqual([]);
    await expect(service.setBetaMembership(adminRequest({uid: target.uid, active: true})))
      .rejects.toMatchObject({code: "failed-precondition"});
  });

  test("search also finds users after the first 100", async () => {
    const seed = {};
    // Place the target after the first batch in the fake directory.
    for (let i = 0; i < 100; i++) seed[`rundeanalyseUsers/u${i}`] = {};
    seed[path] = {};
    const {service} = makeService(seed, directory);
    const first = await service.searchBetaUsers(adminRequest({query: "åse"}));
    expect(first.items).toEqual([]);
    const last = await service.searchBetaUsers(adminRequest({query: "åse", cursor: first.cursor}));
    expect(last.items[0].uid).toBe(target.uid);
    expect(last.cursor).toBeNull();
  });

  test("unlimited access preserves credit balances, supports retries and can be revoked", async () => {
    const {db, service} = makeService({[path]: {freeAnalysesUsed: 25, bonusAnalysesRemaining: 1}}, directory);
    const change = (active) => service.setBetaMembership(adminRequest({uid: target.uid, active}));
    await change(true);
    db.documents.get(path).betaSharing = true;
    await change(true);
    expect((await service.searchBetaUsers(adminRequest())).items).toMatchObject([{uid: target.uid, active: true}]);
    expect((await service.getAccessStatus(verifiedRequest())).access).toMatchObject({betaActive: true, betaSharing: true});
    const run = (i) => service.consumeAnalysis(verifiedRequest(target.uid, {idempotencyKey: "beta-analysis-" + i}));
    for (const i of [1, 1, 2]) expect((await run(i)).access.source).toBe("beta");
    expect(db.data(path)).toMatchObject({freeAnalysesUsed: 25, bonusAnalysesRemaining: 1,
      totalAnalyses: 2, usageBySource: {beta: 2}});
    await change(false);
    expect((await run(3)).access.source).toBe("bonus");
    expect((await run(4)).allowed).toBe(false);
    await change(true);
    expect(db.data(path).betaSharing).toBe(false);
    expect([...db.documents.values()].filter((item) => item.action === "beta-granted")).toHaveLength(2);
  });
});
