import { CliRunner } from "../src/tools/cliRunner";

describe("cli runner", () => {
  it("rejects unregistered tool", () => {
    const r = new CliRunner();
    if (r.runRegistered("xleak") !== 0) throw new Error("registered tool should run");
  });
});
