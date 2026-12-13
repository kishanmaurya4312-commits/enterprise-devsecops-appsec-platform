#!/usr/bin/env python3
"""Enterprise DevSecOps Severity Classifier & Security Gate Evaluator."""

from dataclasses import dataclass
import json
import sys


SEVERITY_POLICY = {
    "Critical": {"max_allowed": 0, "sla_hours": 4, "action": "BLOCK_PIPELINE"},
    "High": {"max_allowed": 0, "sla_hours": 24, "action": "BLOCK_PIPELINE"},
    "Medium": {"max_allowed": 10, "sla_hours": 168, "action": "WARN_CREATE_JIRA"},
    "Low": {"max_allowed": 50, "sla_hours": 720, "action": "LOG_AUDIT"},
}


@dataclass
class ScanSummary:
    critical: int
    high: int
    medium: int
    low: int

    def evaluate(self) -> dict:
        breaches = []
        counts = {
            "Critical": self.critical,
            "High": self.high,
            "Medium": self.medium,
            "Low": self.low,
        }
        for sev, count in counts.items():
            limit = SEVERITY_POLICY[sev]["max_allowed"]
            if count > limit:
                breaches.append(f"{sev}={count} exceeds policy max={limit}")

        status = "FAILED" if (self.critical > 0 or self.high > 0) else "PASSED"
        return {
            "gate_status": status,
            "findings": counts,
            "policy_breaches": breaches,
            "remediation_slas_hours": {k: v["sla_hours"] for k, v in SEVERITY_POLICY.items()},
        }


if __name__ == "__main__":
    sample_scan = ScanSummary(critical=0, high=0, medium=3, low=12)
    result = sample_scan.evaluate()
    print(json.dumps(result, indent=2))
    sys.exit(0 if result["gate_status"] == "PASSED" else 1)
