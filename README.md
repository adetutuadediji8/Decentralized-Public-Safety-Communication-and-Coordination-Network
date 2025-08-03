# Decentralized Public Safety Communication and Coordination Network

A blockchain-based emergency response coordination system built on Stacks using Clarity smart contracts.

## Overview

This system provides a decentralized infrastructure for coordinating emergency response services, optimizing resource allocation, and ensuring effective communication between multiple agencies during critical incidents.

## System Architecture

### Core Contracts

1. **Emergency Call Routing (emergency-routing.clar)**
    - Routes 911 calls to appropriate emergency response agencies
    - Prioritizes calls based on severity and location
    - Maintains agency capacity and availability status

2. **Multi-Agency Coordination (agency-coordination.clar)**
    - Facilitates communication between police, fire, and medical services
    - Manages joint incident responses
    - Tracks agency participation and resource commitment

3. **Public Safety Alerts (safety-alerts.clar)**
    - Distributes emergency warnings to affected populations
    - Manages alert severity levels and geographic targeting
    - Tracks alert delivery and acknowledgment

4. **Resource Sharing (resource-sharing.clar)**
    - Enables emergency agencies to share personnel and equipment
    - Manages resource requests and approvals
    - Tracks resource utilization and availability

5. **Incident Reporting (incident-reporting.clar)**
    - Records emergency response effectiveness metrics
    - Analyzes response times and outcomes
    - Generates improvement recommendations

## Key Features

- **Decentralized Coordination**: No single point of failure
- **Real-time Resource Tracking**: Live updates on agency capacity
- **Geographic Targeting**: Location-based alert and resource distribution
- **Performance Analytics**: Data-driven response optimization
- **Multi-agency Integration**: Seamless communication across services

## Data Structures

### Emergency Types
- Medical Emergency (u1)
- Fire Emergency (u2)
- Police Emergency (u3)
- Natural Disaster (u4)
- Hazmat Incident (u5)

### Severity Levels
- Low (u1)
- Medium (u2)
- High (u3)
- Critical (u4)
- Catastrophic (u5)

### Agency Types
- Police (u1)
- Fire Department (u2)
- Emergency Medical Services (u3)
- Emergency Management (u4)
- Hazmat Team (u5)

## Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd public-safety-network

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (requires Clarinet)
clarinet deploy
\`\`\`

## Usage

### Emergency Call Routing
\`\`\`clarity
;; Route emergency call
(contract-call? .emergency-routing route-emergency-call
u3 ;; emergency-type (police)
u4 ;; severity (critical)
"Downtown Main St" ;; location
"Armed robbery in progress")
\`\`\`

### Multi-Agency Coordination
\`\`\`clarity
;; Create joint incident
(contract-call? .agency-coordination create-joint-incident
u1 ;; incident-id
(list u1 u2 u3) ;; participating agencies
u4 ;; severity
"Multi-vehicle accident with injuries")
\`\`\`

### Public Safety Alerts
\`\`\`clarity
;; Send emergency alert
(contract-call? .safety-alerts send-alert
u4 ;; severity (critical)
"Evacuation order for flood zone"
"Zone-A" ;; target-area
u3600) ;; duration (1 hour)
\`\`\`

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Emergency call routing logic
- Multi-agency coordination workflows
- Alert distribution mechanisms
- Resource sharing protocols
- Incident reporting and analytics

## Security Considerations

- **Access Control**: Role-based permissions for emergency personnel
- **Data Integrity**: Immutable incident records on blockchain
- **Privacy Protection**: Sensitive information handling protocols
- **Audit Trail**: Complete transaction history for accountability

## Performance Metrics

The system tracks key performance indicators:
- Average response time by emergency type
- Resource utilization efficiency
- Inter-agency coordination effectiveness
- Alert delivery success rates
- Incident resolution outcomes

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details
