"use strict";

jest.mock("firebase-admin/app", () => {
  const apps = [];
  return {
    getApps: () => apps,
    initializeApp: jest.fn(() => {
      if (apps.length) throw new Error("duplicate app");
      const app = {name: "[DEFAULT]"};
      apps.push(app);
      return app;
    }),
  };
});
jest.mock("firebase-admin/auth", () => ({getAuth: jest.fn(() => ({}))}));
jest.mock("firebase-admin/firestore", () => ({getFirestore: jest.fn(() => ({}))}));
jest.mock("firebase-functions/v2/https", () => ({
  onCall: (options, handler) => Object.assign(handler, {options}),
  HttpsError: Error,
}));
jest.mock("firebase-functions/params", () => ({
  defineSecret: () => ({value: () => "test-only"}),
}));
jest.mock("../access_service", () => ({
  AccessError: class extends Error {},
  RundeanalyseAccessService: class {
    getAccessStatus() {
      return {allowed: true};
    }

    codeIdForGuestSession(token) {
      return token.length === 43 ? "code-1" : undefined;
    }

    consumeAnalysis(request) {
      if (request.guestSessionCodeId) return {allowed: true, session: request.guestSessionCodeId};
      return {allowed: true, access: {source: "code", codeId: "code-1"}};
    }

    createGuestSession() {
      return Promise.resolve();
    }
  },
}));
test("successive invocations reuse the default Admin app", async () => {
  const {getRundeanalyseAccessStatus} = require("../index");
  await expect(getRundeanalyseAccessStatus({})).resolves.toEqual({allowed: true});
  await expect(getRundeanalyseAccessStatus({})).resolves.toEqual({allowed: true});
  expect(require("firebase-admin/app").initializeApp).toHaveBeenCalledTimes(1);
});

test("uses Firebase Hosting's reserved __session cookie for guest codes", async () => {
  const {consumeRundeanalyseAnalysis} = require("../index");
  const append = jest.fn();

  await consumeRundeanalyseAnalysis({
    data: {code: "LØYPE-123", idempotencyKey: "guest-code-cookie-test"},
    rawRequest: {headers: {}, res: {append}},
  });

  expect(append).toHaveBeenCalledWith(
    "Set-Cookie",
    expect.stringMatching(/^__session=[^;]+; Path=\/api\/consume; HttpOnly; Secure; SameSite=Strict;/),
  );
  const cookie = append.mock.calls[0][1].split(";")[0];
  await expect(consumeRundeanalyseAnalysis({
    rawRequest: {headers: {cookie: `other=value; ${cookie}`}},
  })).resolves.toEqual({allowed: true, session: "code-1"});
});

test("rejects oversized access requests before initializing Admin", async () => {
  jest.resetModules();
  const {getRundeanalyseAccessStatus} = require("../index");
  await expect(getRundeanalyseAccessStatus({
    rawRequest: {rawBody: Buffer.alloc(16385)},
  })).rejects.toThrow("invalid-argument");
  expect(require("firebase-admin/app").initializeApp).not.toHaveBeenCalled();
});

test("code entry has an independent, replenishing budget", async () => {
  jest.resetModules();
  const clock = jest.spyOn(performance, "now").mockReturnValue(0);
  try {
    const {consumeRundeanalyseAnalysis: consume} = require("../index");
    const request = {data: {code: "CLUB"}};
    for (let n = 0; n < 30; n++) await consume(request);
    await expect(consume(request)).rejects.toThrow("unavailable");
    await expect(consume({rawRequest: {headers: {cookie: "__session=%"}}})).resolves.toMatchObject({allowed: true});
    clock.mockReturnValue(1000);
    await expect(consume(request)).resolves.toMatchObject({allowed: true});
  } finally {
    clock.mockRestore();
  }
});

test("every access function honors App Check and scaling settings", () => {
  const previous = process.env.RUNDEANALYSE_ENFORCE_APP_CHECK;
  try {
    process.env.RUNDEANALYSE_ENFORCE_APP_CHECK = "true";
    jest.resetModules();
    for (const handler of Object.values(require("../index"))) {
      expect(handler.options).toMatchObject({enforceAppCheck: true, maxInstances: 5, concurrency: 16});
    }
    process.env.RUNDEANALYSE_ENFORCE_APP_CHECK = "typo";
    jest.resetModules();
    expect(() => require("../index")).toThrow("RUNDEANALYSE_ENFORCE_APP_CHECK");
  } finally {
    if (previous == null) delete process.env.RUNDEANALYSE_ENFORCE_APP_CHECK;
    else process.env.RUNDEANALYSE_ENFORCE_APP_CHECK = previous;
    jest.resetModules();
  }
});
