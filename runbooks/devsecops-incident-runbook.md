# DevSecOps Production Security & Remediation Runbook

## 1. Secret Leak Detected by Gitleaks / TruffleHog
1. **Immediate Containment:** Revoke/rotate the exposed Azure SAS token, Service Principal secret, or API key within **15 minutes**.
2. **History Scrubbing:** Rewrite commit history using `git filter-repo --invert-paths` or BFG Repo-Cleaner, force-push protected branches with SecOps approval.
3. **Prevention:** Enforce `.gitleaks.toml` in pre-commit hooks and migrate secrets to Azure Key Vault + Workload Identity.

## 2. Critical CVE Found in Production ACR Image (Trivy)
1. Identify impacted AKS workloads:
   ```bash
   kubectl get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.containers[*].image}{"\n"}{end}'
   ```
2. Patch base image (`distroless` / `chainguard` / latest RHEL UBI), rebuild SBOM (`syft`), re-scan (`trivy`), re-sign (`cosign`), and roll out via GitOps PR.

## 3. Kubernetes CIS Benchmark Audit (`kube-bench` & `kubescape`)
```bash
kubescape scan framework nsa,mitre --severity-threshold high
kubectl apply -f https://raw.githubusercontent.com/aquasecurity/kube-bench/main/job-aks.yaml
kubectl logs job/kube-bench
```
