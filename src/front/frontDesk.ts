import { GoalCycleEngine } from "../engine/engine";

// Conversation-only front desk. Acts on the framework only via engine tools.
export class FrontDesk {
  constructor(private engine: GoalCycleEngine) {}
  injectDirective(text: string): void { this.engine.injectDirective(text); }
}
