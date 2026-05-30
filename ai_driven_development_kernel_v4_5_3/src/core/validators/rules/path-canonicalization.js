const path = require('path');

/**
 * C002: Path Canonicalization
 * @param {Object} data - The parsed JSON artifact
 * @returns {Array<string>} List of errors
 */
function validate(data) {
  const errors = [];
  const workspaceRoot = process.cwd(); // Assume CLI runs from workspace root

  if (data.target_files) {
    data.target_files.forEach((file) => {
      const p = file.path;

      // Basic checks
      if (p.includes('..') || p.startsWith('/') || p.startsWith('\\') || p.includes('~')) {
        errors.push(`C002: Path not canonical or contains traversal: ${p}`);
        return;
      }

      // Advanced bounds check
      const absolutePath = path.resolve(workspaceRoot, p);
      if (!absolutePath.startsWith(workspaceRoot)) {
        errors.push(`C002: Path violates boundary constraints (escapes workspace root): ${p}`);
      }
    });
  }
  return errors;
}

module.exports = { validate };
