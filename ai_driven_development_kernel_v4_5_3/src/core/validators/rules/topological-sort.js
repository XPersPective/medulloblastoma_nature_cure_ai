/**
 * C003: Topological Sort
 * @param {Object} data - The parsed JSON artifact
 * @returns {Array<string>} List of errors
 */
function validate(data) {
  const errors = [];
  if (data.chrono) {
    let previousStep = null;
    data.chrono.forEach((item) => {
      if (previousStep !== null && item.step <= previousStep) {
        errors.push(`C003: Chrono steps are not strictly increasing at step ${item.step}`);
      }
      previousStep = item.step;
    });
  }
  return errors;
}

module.exports = { validate };
