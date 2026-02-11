
EduProof is a blockchain-based student transcript registry that provides verifiable, tamper-proof education records. Built on the Stacks blockchain using Clarity smart contracts, EduProof ensures the integrity and authenticity of academic credentials while maintaining privacy and security.

## Features

### Core Functionality
- **Student Registration**: Secure student identity management
- **Institution Management**: Authorized educational institution registry
- **Transcript Issuance**: Immutable academic record creation
- **Verification System**: Instant credential verification
- **Grade Management**: Comprehensive academic performance tracking
- **Transfer Credits**: Seamless credit transfer between institutions

### Security Features
- **Immutable Records**: Blockchain-secured academic data
- **Access Control**: Role-based permissions for institutions and students
- **Privacy Protection**: Controlled access to sensitive academic information
- **Audit Trail**: Complete history of all academic record changes

## Smart Contract Architecture

### Main Contract: `student-transcript-registry.clar`

The core contract manages:
- Student profiles and enrollment
- Institution registration and authorization
- Transcript creation and management
- Grade recording and verification
- Credit transfer operations

## Data Structures

### Student Profile
```clarity
{
  student-id: uint,
  student-address: principal,
  full-name: (string-ascii 100),
  date-of-birth: (string-ascii 20),
  student-number: (string-ascii 50),
  status: (string-ascii 20),
  registration-block: uint
}
```

### Institution
```clarity
{
  institution-id: uint,
  name: (string-ascii 100),
  accreditation-number: (string-ascii 50),
  admin-address: principal,
  status: (string-ascii 20),
  registration-block: uint
}
```

### Transcript Record
```clarity
{
  transcript-id: uint,
  student-id: uint,
  institution-id: uint,
  academic-year: (string-ascii 20),
  semester: (string-ascii 20),
  courses: (list 20 course-record),
  gpa: uint,
  credits-earned: uint,
  issue-date: uint,
  status: (string-ascii 20)
}
```

## Usage

### For Educational Institutions
1. Register as an authorized institution
2. Add student records
3. Issue transcripts and grades
4. Verify student credentials
5. Manage transfer credits

### For Students
1. Register student profile
2. View personal transcripts
3. Grant access permissions
4. Request transcript verification
5. Transfer credits between institutions

### For Employers/Verifiers
1. Verify student credentials
2. Check transcript authenticity
3. Validate academic achievements

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd eduproof

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to local testnet
clarinet integrate
```

### Testing
```bash
# Run all tests
clarinet test

# Run specific test
clarinet test tests/student-transcript-registry_test.ts
```

## API Reference

### Public Functions

#### Student Management
- `register-student`: Register a new student
- `update-student-status`: Update student status
- `get-student-info`: Retrieve student information

#### Institution Management
- `register-institution`: Register educational institution
- `update-institution-status`: Modify institution status
- `get-institution-info`: Get institution details

#### Transcript Operations
- `issue-transcript`: Create new transcript record
- `add-course-grade`: Add course and grade to transcript
- `verify-transcript`: Verify transcript authenticity
- `transfer-credits`: Process credit transfers

#### Verification Functions
- `verify-student-credential`: Verify student credentials
- `check-transcript-validity`: Validate transcript status
- `get-academic-history`: Retrieve complete academic record

## Security Considerations

- Only authorized institutions can issue transcripts
- Students control access to their records
- All operations are logged on-chain
- Cryptographic verification ensures data integrity

## Future Enhancements

- Integration with existing Student Information Systems
- Multi-language support
- Advanced analytics and reporting
- Mobile application development
- Cross-chain compatibility

## License

MIT License - See LICENSE file for details

## Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## Support

For questions and support, please open an issue on the GitHub repository.

---

**EduProof**: Securing the future of academic credentials on the blockchain.