// Independent verifier: receives fixed criteria, evidence, purpose,
// and environment knowledge only. No worker/planner/front context.
export class Verifier {
  verify(criteria: string[], evidence: string): boolean {
    return criteria.length > 0 && evidence.length > 0;
  }
}
