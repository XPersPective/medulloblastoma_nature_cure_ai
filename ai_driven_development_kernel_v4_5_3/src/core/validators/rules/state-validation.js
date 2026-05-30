/**
 * C004: State Validation Rule
 * Ensures that an ESCALATION_SIGNAL has a logically valid state_snapshot.
 */
function validate(data) {
  const errors = [];

  // If this is an ESCALATION_SIGNAL, it must have a state_snapshot
  if (data.escalation_id) {
    if (!data.state_snapshot) {
      errors.push('C004: State Validation - ESCALATION_SIGNAL is missing state_snapshot.');
    } else {
      const state = data.state_snapshot.current_state;
      const validStates = [
        'STATE_1_MANIFEST',
        'STATE_2_INJECT',
        'STATE_3_VERIFY',
        'STATE_4_OUTPUT',
        'HALT',
      ];

      if (!validStates.includes(state)) {
        errors.push(
          `C004: State Validation - Invalid current_state '${state}'. Expected one of: ${validStates.join(', ')}.`
        );
      }

      // If state is STATE_2_INJECT or STATE_3_VERIFY, commit_hash should be present to allow rollback
      if (
        (state === 'STATE_2_INJECT' || state === 'STATE_3_VERIFY') &&
        !data.state_snapshot.commit_hash
      ) {
        errors.push(
          'C004: State Validation - Missing commit_hash in state_snapshot during active execution state.'
        );
      }
    }
  }

  return errors;
}

module.exports = { validate };
