# School Bus Video Surveillance Management

A blockchain-based student safety platform managing onboard camera systems, reviewing incident footage, and coordinating disciplinary actions to ensure student safety during transportation.

## Overview

This smart contract system enables school districts to manage bus camera systems, document incidents captured on video, review footage, coordinate investigations, and support disciplinary processes with transparent, immutable records.

## Features

### Camera System Management
- **Bus Registration**: Register school buses with camera system specifications
- **Camera Installation Tracking**: Document camera installations and configurations
- **System Status Monitoring**: Track operational status of camera systems
- **Maintenance Records**: Log maintenance and repairs for camera equipment

### Incident Management
- **Incident Reporting**: Record incidents captured by bus cameras
- **Footage Documentation**: Link video footage to specific incidents
- **Review Coordination**: Assign and track incident reviews
- **Investigation Management**: Coordinate multi-party investigations

### Disciplinary Process Support
- **Violation Documentation**: Record policy violations captured on video
- **Disciplinary Actions**: Track actions taken in response to incidents
- **Appeal Processing**: Manage appeals related to disciplinary decisions
- **Compliance Tracking**: Monitor adherence to safety policies

## Smart Contract: bus-surveillance-manager

The core contract manages:
- Bus and camera system registration
- Incident recording and documentation
- Footage review and investigation coordination
- Disciplinary action tracking
- Compliance and reporting

### Key Functions

- `register-bus`: Register a school bus with camera system
- `report-incident`: Record an incident captured on camera
- `assign-review`: Assign incident for review
- `record-investigation`: Document investigation findings
- `log-disciplinary-action`: Record disciplinary measures taken
- `update-incident-status`: Update incident resolution status

## Technical Architecture

### Data Structures

**Bus Registry**
- Bus ID and identification number
- Camera system specifications
- Installation date
- Operational status
- Maintenance history

**Incident Records**
- Incident ID
- Bus ID and route information
- Date and time of incident
- Incident type and severity
- Footage reference
- Review status

**Investigation Records**
- Investigation ID
- Assigned reviewers
- Findings and conclusions
- Recommended actions
- Resolution status

**Disciplinary Actions**
- Action ID
- Related incident
- Student/driver involved
- Action type
- Outcome and appeals

## Benefits

- **Student Safety**: Enhanced monitoring and incident response
- **Transparency**: Immutable records of incidents and actions
- **Accountability**: Clear audit trail for all stakeholders
- **Efficiency**: Streamlined incident review and investigation processes
- **Compliance**: Documented adherence to safety policies and regulations

## Getting Started

### Prerequisites
- Clarinet installed
- Understanding of Clarity smart contracts
- Knowledge of school transportation safety requirements

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd School-bus-video-surveillance-management

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Usage Example

```clarity
;; Register a school bus
(contract-call? .bus-surveillance-manager register-bus
  "BUS-001"
  "4-camera HD system"
  u1234567890)

;; Report an incident
(contract-call? .bus-surveillance-manager report-incident
  "INC-001"
  "BUS-001"
  "Student misconduct"
  u1234567890)

;; Assign for review
(contract-call? .bus-surveillance-manager assign-review
  "INC-001"
  'ST1REVIEWER...)
```

## Safety and Privacy

- **Access Control**: Role-based permissions for viewing and reviewing footage
- **Data Protection**: Secure handling of sensitive student information
- **Retention Policies**: Compliance with data retention requirements
- **Privacy Compliance**: Adherence to student privacy regulations

## Use Cases

1. **School Districts**: Manage bus safety monitoring programs
2. **Transportation Directors**: Oversee camera systems and incident response
3. **School Administrators**: Review incidents and coordinate disciplinary actions
4. **Safety Officers**: Conduct investigations and analyze safety trends
5. **Parents**: Receive transparent documentation of incidents involving their children

## License

MIT License

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
