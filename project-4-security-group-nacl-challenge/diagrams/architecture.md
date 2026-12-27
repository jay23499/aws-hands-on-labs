# Proposed AWS Architecture

```mermaid
flowchart TD
    I[Internet] --> IGW[Internet Gateway]
    IGW --> RT[Public Route Table]
    RT --> NA[NACL A]
    RT --> NB[NACL B]
    NA --> SGA[Security Group A]
    NB --> SGB[Security Group B]
    SGA --> EA[EC2 A - Apache]
    SGB --> EB[EC2 B - Apache]
    EA -->|HTTP allowed| EB
    EA <-->|ICMP| EB
```
