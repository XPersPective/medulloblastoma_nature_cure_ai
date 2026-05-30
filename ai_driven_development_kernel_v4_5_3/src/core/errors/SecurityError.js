class SecurityError extends Error {
  constructor(message, violations = []) {
    super(message);
    this.name = 'SecurityError';
    this.violations = violations;
  }
}

module.exports = SecurityError;
