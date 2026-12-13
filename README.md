<div align="center">

# Enterprise DevSecOps & Application Security Engineering

[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-Security_Gates-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![Trivy](https://img.shields.io/badge/Trivy-Container_%26_IaC-1904DA?style=for-the-badge&logo=aquasecurity&logoColor=white)](https://trivy.dev/)
[![SonarQube](https://img.shields.io/badge/SonarQube-SAST_Quality_Gate-4E9BCD?style=for-the-badge&logo=sonarqube&logoColor=white)](https://www.sonarsource.com/)
[![OPA](https://img.shields.io/badge/OPA_Conftest-Policy_as_Code-7D9199?style=for-the-badge&logo=openpolicyagent&logoColor=white)](https://www.openpolicyagent.org/)
[![Cosign](https://img.shields.io/badge/Sigstore-Syft_SBOM_%26_Cosign-4353FF?style=for-the-badge)](https://www.sigstore.dev/)

**End-to-end Zero-Trust DevSecOps platform embedding automated Secret Scanning (Gitleaks/TruffleHog), SAST (SonarQube/Semgrep), SCA (OWASP Dependency-Check), IaC Security (Checkov/tfsec), Kubernetes Auditing (Kubescape/Kube-bench), SBOM (Syft), Image Signing (Cosign), Policy-as-Code (OPA/Conftest), and DAST (OWASP ZAP) into GitHub Actions & Azure DevOps.**

</div>

---

## DevSecOps CI/CD Security Gate Architecture

```mermaid
flowchart LR
    Commit["Developer Push / PR"] --> Secrets["Secret Scan: Gitleaks + TruffleHog"]
    Secrets --> SAST["SAST & SCA: SonarQube + Semgrep + OWASP Dep-Check"]
    SAST --> IaC["IaC & Policy: Checkov + tfsec + OPA Conftest"]
    IaC --> K8sAudit["K8s Posture: Kubescape + Kube-bench"]
    K8sAudit --> Build["Build Container Image + Syft CycloneDX SBOM"]
    Build --> Trivy["Trivy Image Gate (Block Critical/High)"]
    Trivy --> Cosign["Cosign OIDC Sign & Verify"]
    Cosign --> DAST["OWASP ZAP DAST Baseline on Staging"]
    DAST --> Gate["Consolidated Compliance & Severity Gate"]
```

---

## Security Gate Severity Policy

| Severity | Pipeline Action | Max Allowed | Remediation SLA |
|---|---|---|---|
| **Critical** | Hard Block (`exit 1`) | `0` | `4 hours` |
| **High** | Hard Block (`exit 1`) | `0` | `24 hours` |
| **Medium** | Warning + Auto Jira Ticket | `10` | `7 days` |
| **Low** | Logged in Compliance Audit | `50` | `30 days` |

---

## Repository Structure

```text
enterprise-devsecops-appsec-platform/
├── .gitignore
├── README.md
├── ci-workflows/github-actions/
│   └── devsecops-pipeline.yml             # 4-stage GitHub Actions DevSecOps workflow (copy to .github/workflows/)
├── azure-pipelines/
│   └── azure-devsecops-pipeline.yml       # Enterprise Azure DevOps YAML security gates
├── scanners/
│   ├── sonar-project.properties           # SonarQube SAST quality gate config
│   ├── semgrep-rules.yml                  # Custom OWASP Top 10 Semgrep rules
│   ├── .gitleaks.toml                     # Custom Azure SAS & secret detection rules
│   └── zap-baseline-rules.conf            # OWASP ZAP DAST fail/warn thresholds
├── policies/opa/
│   ├── k8s-security.rego                  # Conftest K8s PSS & immutable tag policy
│   └── terraform-security.rego            # Conftest Azure HTTPS & NSG zero-trust policy
├── scripts/
│   ├── security-gate-evaluator.py         # Severity classifier & SLA compliance evaluator
│   └── sbom-sign-verify.sh                # Syft SBOM + Trivy + Cosign keyless signing
├── compliance/
│   └── owasp-top10-remediation-matrix.md  # OWASP Top 10 mapping to automated controls
└── runbooks/
    └── devsecops-incident-runbook.md      # Secret leak, Critical CVE & Kube-bench runbooks
```

---

## Quick Start

```bash
# 1. Evaluate OPA Conftest policies against Kubernetes manifests
conftest test path/to/k8s-manifests -p policies/opa/k8s-security.rego

# 2. Run Consolidated Security Gate Evaluator
python3 scripts/security-gate-evaluator.py

# 3. Generate SBOM, Scan Image & Sign with Cosign
bash scripts/sbom-sign-verify.sh acrenterpriseprod001.azurecr.io/payments-api:1.4.2
```

---

## Author

**Kishan Maurya** — Senior DevSecOps & Azure Platform Engineer  
[LinkedIn](https://www.linkedin.com/in/kishan-devops) • [Email](mailto:Kishan.maurya4312@gmail.com)
