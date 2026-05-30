const cycleDetection = require('./rules/cycle-detection');
const pathCanonicalization = require('./rules/path-canonicalization');
const topologicalSort = require('./rules/topological-sort');
const stateValidation = require('./rules/state-validation');

/**
 * Registry mapping ADDK artifact types to their corresponding custom validation rules.
 * This ensures the validation logic adheres to the Open/Closed Principle.
 */
const RuleRegistry = {
  DIRECTIVE_ARTIFACT: [pathCanonicalization, topologicalSort],
  BLUEPRINT: [cycleDetection],
  CONTRACT: [],
  REVERSE_SYNC: [],
  MANIFEST: [],
  DIAGNOSTIC_DATA: [],
  ESCALATION_SIGNAL: [stateValidation],
};

/**
 * Gets the custom validation rules for a specific artifact type.
 * @param {string} type - Artifact type
 * @returns {Array<{validate: Function}>} Array of rule modules
 */
function getRulesForType(type) {
  return RuleRegistry[type] || [];
}

module.exports = {
  getRulesForType,
  RuleRegistry,
};
