import { AppError } from "../src/errors";
import { requireRecentLogin } from "../src/guards";
import { hashId, sanitize } from "../src/safeLog";
import { ownerOfMediaPath } from "../src/usage";

describe("safeLog", () => {
  it("drops content fields and never logs raw ids", () => {
    const out = sanitize({ fn: "x", text: "gizli günlük", title: "t", purchaseToken: "tok", uidHash: hashId("alice"), count: 2 });
    expect(out).toEqual({ fn: "x", uidHash: hashId("alice"), count: 2 });
    expect(hashId("alice")).not.toContain("alice");
  });
});

describe("account deletion guard", () => {
  it("requires a recent sign-in", () => {
    expect(() => requireRecentLogin(undefined, 1000)).toThrow(AppError);
    expect(() => requireRecentLogin(1000 - 3600, 1000)).toThrow(AppError);
    expect(() => requireRecentLogin(1000 - 60, 1000)).not.toThrow();
  });
});

describe("media path", () => {
  it("parses owner only for media paths", () => {
    expect(ownerOfMediaPath("users/abc/media/x.jpg")).toBe("abc");
    expect(ownerOfMediaPath("users/abc/other/x.jpg")).toBeNull();
    expect(ownerOfMediaPath("users/abc/media/a/b.jpg")).toBeNull();
    expect(ownerOfMediaPath(undefined)).toBeNull();
  });
});
