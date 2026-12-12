import { Verifier } from "../src/verifier/verifier";

describe("verifier", () => {
  it("judges only fixed criteria", () => {
    const v = new Verifier();
    if (!v.verify(["criterion"], "evidence")) throw new Error("expected pass");
  });
});
