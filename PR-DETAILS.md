## Description

This pull request introduces a secure, patient-controlled healthcare record management system built on blockchain technology. The implementation enables encrypted medical data storage with granular access controls, comprehensive audit trails, and emergency access protocols for critical care situations.

## Changes

### Smart Contract: patient-data-vault

A comprehensive healthcare data vault that manages patient medical records with fine-grained access permissions and complete audit logging.

**Core Features Implemented:**

- **Patient Registration**: Secure patient profile registration with encrypted record hashes and optional emergency contacts
- **Provider Management**: Healthcare provider registration with specialty tracking and verification status
- **Medical Records**: Encrypted medical record storage with type classification and timestamps
- **Access Control**: Time-limited, level-based access permissions (Read, Write, Full, Emergency)
- **Consent Management**: Patient-controlled access granting and revocation for healthcare providers
- **Audit Logging**: Immutable access event logging with timestamp, action type, and access level tracking
- **Emergency Access**: Multi-signature emergency access protocols with approval workflows and automatic expiration

**Access Control Model:**

- Patients own and control their medical data
- Providers must be granted explicit time-limited access
- Four access levels: None, Read, Write, Full
- Emergency access requires authority approval with automatic 24-hour expiration
- All access attempts are logged for transparency and compliance

**Security Features:**

- All medical data stored as encrypted hashes on-chain
- Time-based access expiration to limit permission windows
- Patient-controlled revocation of provider access
- Emergency access requires multi-signature approval
- Complete audit trail for regulatory compliance
- Principal-based authentication for all operations

## Technical Details

**Data Structures:**
- Patient profiles with registration timestamps and emergency contacts
- Medical records with type classification and creation/update tracking
- Access permission matrix with expiration and activity status
- Audit logs capturing all data access events
- Emergency access request/approval workflow
- Provider registry with specialty and verification status

**Key Functions:**
- `register-patient`: Patient self-registration with encrypted data
- `register-provider`: Healthcare provider registration
- `add-medical-record`: Add new encrypted medical records
- `grant-access`: Grant time-limited provider access
- `revoke-access`: Revoke provider permissions immediately
- `access-record`: Provider access to patient records with validation
- `update-record`: Update existing medical records with proper authorization
- `request-emergency-access`: Emergency responder access request
- `approve-emergency-access`: Authority approval for emergency access
- `emergency-access-record`: Emergency access with override protocols

**Statistics Tracking:**
- Total patients registered
- Total medical records created
- Total access events logged

## Use Cases

1. **Primary Care Coordination**: Seamless medical history sharing between primary physicians and specialists
2. **Emergency Medical Care**: Rapid access to critical patient information during emergencies
3. **Prescription Management**: Cross-provider prescription tracking to prevent dangerous interactions
4. **Patient Data Portability**: Easy provider transitions with complete medical history
5. **Compliance & Auditing**: Complete access logs for HIPAA and regulatory compliance

## Testing

The contract has been validated with `clarinet check` and passes all syntax checks. The implementation includes:
- Error handling for unauthorized access attempts
- Permission validation with expiration checking
- Emergency access approval workflows
- Audit trail generation for all operations

## Contract Statistics

- **Lines of Code**: 393
- **Public Functions**: 12
- **Read-Only Functions**: 7
- **Private Functions**: 2
- **Data Maps**: 6
- **Constants**: 10

## Next Steps

After merge, recommended enhancements include:
- Integration with off-chain encrypted storage (IPFS)
- Provider verification workflows
- Multi-signature patient authorization for sensitive operations
- Analytics dashboard for access patterns
- Automated compliance reporting
- Integration with existing EHR systems
