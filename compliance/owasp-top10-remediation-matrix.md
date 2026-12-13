# OWASP Top 10 & Supply Chain Compliance Matrix

| OWASP Category | Automated Scanner Gate | Policy / Remediation Control |
|---|---|---|
| **A01 Broken Access Control** | OPA Conftest + Kubescape | Enforce Kubernetes RBAC least privilege, disable `automountServiceAccountToken` |
| **A02 Cryptographic Failures** | Semgrep + Checkov + Gitleaks | Block MD5/SHA1, enforce HTTPS-only Azure Storage & TLS 1.3 |
| **A03 Injection** | Semgrep SAST + OWASP ZAP DAST | Block string-formatted SQL/shell calls and reflected XSS/SQLi |
| **A05 Security Misconfiguration** | Checkov + tfsec + Kube-bench | CIS Kubernetes Benchmark checks, non-root containers, drop `ALL` capabilities |
| **A06 Vulnerable Components** | OWASP Dependency-Check + Trivy + Syft | Generate CycloneDX SBOM per build; fail pipeline on CVSS >= 7.0 |
| **A08 Software & Data Integrity** | Cosign + GitHub OIDC | Sign every ACR artifact and verify signature at admission |
| **A09 Security Logging Failures** | SonarQube + Fluent Bit Audit | Structured audit trails and SARIF upload to GitHub Security tab |
