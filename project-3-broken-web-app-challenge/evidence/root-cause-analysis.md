# Root Cause Analysis

| Issue | Diagnosis | Recovery |
| --- | --- | --- |
| ALB accessibility | Incorrect subnet placement | Enabled local listener access |
| Target registration | Missing target group attachment | Registered both web servers |
| Network connectivity | Incorrect web security group port | Enabled backend HTTP connectivity |
| Health checks | Incorrect health check filename | Corrected the health check path |

## Results

- All four simulated infrastructure faults resolved.
- Seven recovery tests passed.
- Both backend servers healthy.
- Round-robin request distribution verified.
- Reproducibility testing passed.
- Original CloudFormation template remained unchanged.

## Environment

Docker, Python, Apache and AWS CloudFormation analysis.

No live AWS infrastructure was deployed because of
AWS Organizations service control policy restrictions.
