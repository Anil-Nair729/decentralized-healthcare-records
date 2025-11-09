# Decentralized Healthcare Records

A secure, patient-controlled healthcare record system that enables seamless data sharing between medical providers while maintaining privacy.

## Overview

This blockchain-based healthcare platform puts patients in complete control of their medical data while enabling secure, authorized access for healthcare providers. The system maintains encrypted medical histories, prescription tracking, appointment scheduling, and emergency access protocols for critical care situations.

## Features

### Patient Data Management
- **Encrypted Medical Records**: All patient data is stored with end-to-end encryption
- **Granular Access Controls**: Patients can grant or revoke access to specific providers for specific records
- **Audit Trails**: Complete transparency of who accessed what data and when
- **Emergency Override**: Critical care protocols allow emergency access with proper authorization

### Healthcare Provider Integration
- **Seamless Data Sharing**: Authorized providers can access relevant medical histories instantly
- **Consent Management**: Transparent consent protocols between patients and providers
- **Prescription Tracking**: Complete medication history and current prescriptions
- **Appointment Scheduling**: Integrated scheduling with medical record access

### Security & Privacy
- **Patient-Controlled Access**: Only patients can grant initial access permissions
- **Time-Limited Access**: Temporary access grants that expire automatically
- **Immutable Audit Logs**: All data access events are permanently recorded
- **Emergency Protocols**: Secure override mechanisms for life-threatening situations

## Smart Contracts

### patient-data-vault
The core contract managing encrypted patient medical records with comprehensive access control and audit functionality.

**Key Functions:**
- Register patient profiles and medical records
- Grant and revoke provider access permissions
- Log all data access events with timestamps
- Emergency access protocols with proper authorization
- Consent management for data sharing
- Audit trail queries and reporting

## Use Cases

1. **Primary Care Coordination**: Enable seamless sharing of medical history between primary care physicians and specialists
2. **Emergency Care**: Provide emergency responders with critical medical information during emergencies
3. **Prescription Management**: Track all prescriptions across different providers to prevent dangerous interactions
4. **Patient Portability**: Allow patients to easily move between healthcare providers with complete medical history
5. **Research Participation**: Enable patients to selectively share anonymized data for medical research

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain wallet
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/[username]/decentralized-healthcare-records.git

# Navigate to project directory
cd decentralized-healthcare-records

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

## Technical Architecture

### Data Structure
- Patient records are hashed and stored on-chain with encryption metadata
- Actual medical data stored off-chain with decentralized storage (IPFS)
- Access permissions maintained in smart contract state
- Audit logs stored immutably on-chain

### Access Control Model
1. Patient registers and becomes record owner
2. Patient grants time-limited access to providers
3. Providers can view/update records within permission scope
4. All access events logged with timestamps and details
5. Patients can revoke access at any time

### Emergency Access
- Designated emergency responders can request emergency access
- Emergency access requires multi-signature authorization
- All emergency access events are flagged and audited
- Temporary emergency access auto-expires after critical period

## Security Considerations

- All sensitive data encrypted before storage
- Private keys never exposed to contracts
- Access permissions use time-locks and expiration
- Emergency access requires multiple authorizations
- Complete audit trail prevents unauthorized access
- Regular security audits recommended

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests for any enhancements.

## License

MIT License - see LICENSE file for details

## Disclaimer

This system is designed for healthcare data management but should be deployed with proper legal, security, and compliance review. Always ensure compliance with HIPAA, GDPR, and other relevant healthcare data regulations in your jurisdiction.
