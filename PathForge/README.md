# PathForge

A Bitcoin-native learning and certification platform built on Stacks blockchain.

## Overview

PathForge is a decentralized educational system for managing student records, tracking course completions, and issuing verifiable credentials on-chain. The platform enables transparent learning progression and immutable certification records backed by Bitcoin's security.

## Features

- **Student Enrollment**: Onboard new learners with initial mastery rankings
- **Course Management**: Academy directors can create courses with certification values and difficulty tiers
- **Progress Tracking**: Students can begin and complete courses with verified records on-chain
- **Credential Issuance**: Automatic distribution of verifiable credentials upon course completion
- **Mastery System**: Dynamic ranking based on accumulated knowledge tokens
- **Transparent Analytics**: Read-only functions for querying student profiles, course details, and platform statistics

## Contract Functions

### Public Functions

#### `enroll-student`
Initializes a new student profile with default values.

**Returns:** `(ok true)` or error code

#### `create-course (title, certification-value, difficulty-tier)`
Creates a new course (academy director only).

**Parameters:**
- `title`: Course title (max 50 characters)
- `certification-value`: Credential value for completion
- `difficulty-tier`: Complexity metric

**Returns:** New course ID or error code

#### `begin-course (course-id)`
Starts progress tracking for a specific course.

**Parameters:**
- `course-id`: ID of the course to begin

**Returns:** `(ok true)` or error code

#### `graduate-course (course-id, performance-score)`
Completes a course and issues credentials.

**Parameters:**
- `course-id`: ID of the completed course
- `performance-score`: Achievement metric

**Returns:** `{ cert-value, new-mastery }` or error code

#### `export-credentials`
Claims all accumulated credentials from completed courses.

**Returns:** `{ exported-credentials, remaining-count }` or error code

### Read-Only Functions

#### `get-student-profile (student)`
Retrieves complete profile data for a student.

#### `get-course-info (course-id)`
Returns details about a specific course.

#### `get-student-progress (student, course-id)`
Fetches progress and completion status for a student's course.

#### `get-total-certifications-issued`
Returns total credentials issued across the platform.

## Data Structures

### Student Profile
```clarity
{
  mastery-rank: uint,
  knowledge-tokens: uint,
  credential-count: uint,
  courses-completed: uint,
  last-enrolled: uint
}
```

### Course
```clarity
{
  title: (string-ascii 50),
  certification-value: uint,
  difficulty-tier: uint,
  is-available: bool
}
```

### Course Progress
```clarity
{
  mastery-percentage: uint,
  certification-earned: bool,
  timestamp-completed: uint
}
```

## Error Codes

- `u401` - Access denied (not academy director)
- `u402` - Insufficient mastery
- `u403` - Invalid course ID
- `u404` - Credential already exists
- `u405` - Course closed/unavailable
- `u406` - Student already enrolled
- `u407` - Student not enrolled
- `u408` - Course not started

## Deployment

Deploy using Clarinet or Stacks CLI:

```bash
clarinet contract deploy pathforge
```

## Testing

Run the test suite:

```bash
clarinet test
```

## Use Cases

- **Online Learning Platforms**: Issue blockchain-verified certificates
- **Corporate Training**: Track employee skill development with immutable records
- **Academic Institutions**: Supplement traditional degrees with blockchain credentials
- **Professional Development**: Create verifiable continuing education records
- **Bootcamps & Workshops**: Provide portable, verifiable proof of completion

## Benefits

- **Immutable Records**: All credentials are permanently stored on Bitcoin via Stacks
- **Portability**: Students own their credentials and can share them anywhere
- **Verification**: Employers and institutions can instantly verify authenticity
- **Transparency**: Complete audit trail of learning progression
- **Decentralization**: No single point of failure or control

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.