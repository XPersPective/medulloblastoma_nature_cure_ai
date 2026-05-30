const GENERIC_ERROR_MESSAGES = ['test failed', 'error', 'failed'];
const TIMEOUT_KEYWORD = 'timeout';

/**
 * Calculates the evidence quality score based on the diagnostic data provided.
 * @param {Object} evidenceChain - The evidence chain object from DIAGNOSTIC_DATA.
 * @returns {number} Score from 0 to 100.
 */
function calculateEvidenceScore(evidenceChain) {
  let score = 0;

  if (!evidenceChain) return score;

  // 1. Stack Trace Mevcudiyeti (Max: 40)
  if (evidenceChain.stack_trace_file) {
    // If it's just a generic node_modules error without local context, reduce points
    if (
      evidenceChain.stack_trace_file.includes('node_modules/') ||
      evidenceChain.stack_trace_file.includes('internal/')
    ) {
      score += 10;
    } else {
      score += 40;
    }
  }

  // 2. Hatalı Satır Netliği (Max: 30)
  if (evidenceChain.line_number !== null && evidenceChain.line_number !== undefined) {
    score += 30;
  }

  // 3. Beklenen vs Gerçekleşen (Max: 30)
  const expectedVsActual = evidenceChain.expected_vs_actual;
  if (
    expectedVsActual &&
    typeof expectedVsActual === 'string' &&
    expectedVsActual.trim().length > 10
  ) {
    const lowerText = expectedVsActual.toLowerCase();

    // Jenerik hata ifadeleri zayıftır.
    if (GENERIC_ERROR_MESSAGES.includes(lowerText)) {
      score += 0;
    } else if (lowerText.includes(TIMEOUT_KEYWORD) && score < 70) {
      score += 10;
    } else {
      score += 30;
    }
  }

  return Math.min(score, 100);
}

/**
 * Determines the action classification based on the score.
 * @param {number} score
 * @returns {string} STRONG, MEDIUM, or WEAK
 */
function getClassification(score) {
  if (score >= 70) return 'STRONG';
  if (score >= 40) return 'MEDIUM';
  return 'WEAK';
}

module.exports = {
  calculateEvidenceScore,
  getClassification,
};
