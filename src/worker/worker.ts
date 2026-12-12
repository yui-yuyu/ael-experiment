import { CliRunner } from "../tools/cliRunner";

export class Worker {
  constructor(private cli: CliRunner) {}
  execute(goal: string): number { void goal; return this.cli.runRegistered("xleak"); }
}
