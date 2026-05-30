const fs = require('node:fs/promises');
const SecurityError = require('../errors/SecurityError');

const SECRET_PATTERNS = [
  {
    name: 'Generic Secret Token',
    regex:
      /(api_key|apikey|secret|token|password|auth|credential)[\s:=]+['"][a-zA-Z0-9_\-\.]{15,}['"]/i,
  },
  { name: 'AWS Access Key ID', regex: /AKIA[0-9A-Z]{16}/ },
  { name: 'GitHub Personal Access Token', regex: /ghp_[a-zA-Z0-9]{36}/ },
  { name: 'Slack Token', regex: /xox[baprs]-[0-9]{10,13}-[a-zA-Z0-9]{24}/ },
  { name: 'RSA/SSH Private Key', regex: /-----BEGIN PRIVATE KEY-----/ },
];

/**
 * Checks a given text (e.g. file content) for hardcoded secrets.
 * @param {string} content - The text to check.
 * @returns {Array<string>} List of error messages.
 */
function scanForSecrets(content) {
  const errors = [];
  for (const pattern of SECRET_PATTERNS) {
    if (pattern.regex.test(content)) {
      errors.push(`Hardcoded secret detected: ${pattern.name}`);
    }
  }
  return errors;
}

/**
 * Validates environment variables against a whitelist and forbidden patterns.
 * @param {Array<string>} envVars - List of environment variable names to check.
 * @param {Object} config - The whitelist configuration { allowed: [], forbidden_patterns: [] }.
 * @returns {Array<string>} List of error messages.
 */
function validateEnvVars(envVars, config) {
  const errors = [];
  if (!config) return errors;

  const allowed = new Set(config.allowed || []);
  const forbidden = (config.forbidden_patterns || []).map((p) => new RegExp(p));

  for (const envVar of envVars) {
    // Check forbidden first
    let isForbidden = false;
    for (const regex of forbidden) {
      if (regex.test(envVar)) {
        errors.push(`Environment variable matches forbidden pattern: ${envVar}`);
        isForbidden = true;
        break;
      }
    }

    // Check allowed
    if (!isForbidden && allowed.size > 0 && !allowed.has(envVar)) {
      errors.push(`Environment variable not in whitelist: ${envVar}`);
    }
  }

  return errors;
}

/**
 * Reads a file asynchronously and scans it for secrets.
 * @param {string} filePath
 * @returns {Promise<void>} Throws SecurityError if secrets are found.
 */
async function scanFile(filePath) {
  try {
    const content = await fs.readFile(filePath, 'utf8');
    const errors = scanForSecrets(content);

    if (errors.length > 0) {
      throw new SecurityError('Security check failed for file: ' + filePath, errors);
    }
  } catch (err) {
    if (err instanceof SecurityError) {
      throw err;
    }
    throw new Error(`Failed to read file ${filePath}: ${err.message}`);
  }
}

module.exports = {
  scanForSecrets,
  validateEnvVars,
  scanFile,
};
