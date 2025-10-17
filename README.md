# 🎓 Learn2Earn Protocol

A gamified learning platform that rewards students with tokens for completing courses, lessons, and quizzes while enabling instructors to monetize their educational content on the Stacks blockchain.

## ✨ Features

📚 **Course Creation**: Instructors can create structured courses with lessons and quizzes  
🎯 **Gamified Learning**: Earn points and tokens for completing educational content  
📈 **Progress Tracking**: Comprehensive tracking of student learning progress  
🧠 **Quiz System**: Interactive assessments with instant feedback and rewards  
🏆 **Achievement System**: Student profiles with badges, levels, and statistics  
💰 **Revenue Sharing**: Fair compensation for instructors based on course completions  

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/getting-started) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for interaction

### Installation

```bash
git clone <your-repo>
cd learn2earn-protocol
clarinet check
```

### Running Tests

```bash
npm install
npm test
```

## 📋 Contract Functions

### 👩‍🏫 Instructor Functions

#### `create-course`
Create a new course with title, description, and difficulty level.

```clarity
(contract-call? .learn2earn create-course "Blockchain Basics" "Learn the fundamentals of blockchain technology" u5)
```

**Parameters:**
- `title`: Course title (max 100 characters)
- `description`: Course description (max 500 characters) 
- `difficulty`: Difficulty level (1-10, affects reward multiplier)

#### `create-lesson`
Add a lesson to an existing course.

```clarity
(contract-call? .learn2earn create-lesson u1 "Introduction to Bitcoin" 0x1234567890abcdef... u100)
```

**Parameters:**
- `course-id`: ID of the course
- `title`: Lesson title (max 100 characters)
- `content-hash`: Hash of the lesson content
- `points`: Reward points for completion

#### `create-quiz`
Add a quiz to a lesson for assessment.

```clarity
(contract-call? .learn2earn create-quiz u1 0xquestion123... 0xanswer456... u50)
```

**Parameters:**
- `lesson-id`: ID of the lesson
- `question-hash`: Hash of the quiz question
- `answer-hash`: Hash of the correct answer
- `points`: Reward points for correct answer

### 🎓 Student Functions

#### `enroll-course`
Enroll in a course to start learning.

```clarity
(contract-call? .learn2earn enroll-course u1)
```

#### `start-lesson`
Begin a specific lesson within an enrolled course.

```clarity
(contract-call? .learn2earn start-lesson u1)
```

#### `complete-lesson`
Mark a lesson as completed and claim rewards.

```clarity
(contract-call? .learn2earn complete-lesson u1)
```

#### `take-quiz`
Attempt a quiz by providing your answer hash.

```clarity
(contract-call? .learn2earn take-quiz u1 0xmyanswer123...)
```

#### `complete-course`
Finish an entire course and claim final rewards.

```clarity
(contract-call? .learn2earn complete-course u1)
```

### 📈 Query Functions

#### `get-course`
Retrieve course information by ID.

```clarity
(contract-call? .learn2earn get-course u1)
```

#### `get-lesson`
Get lesson details by ID.

```clarity
(contract-call? .learn2earn get-lesson u1)
```

#### `get-quiz`
Retrieve quiz information by ID.

```clarity
(contract-call? .learn2earn get-quiz u1)
```

#### `get-enrollment`
Check enrollment status for a student in a course.

```clarity
(contract-call? .learn2earn get-enrollment u1 'ST1STUDENT...)
```

#### `get-lesson-progress`
View lesson completion progress for a student.

```clarity
(contract-call? .learn2earn get-lesson-progress u1 'ST1STUDENT...)
```

#### `get-quiz-attempt`
Get quiz attempt history for a student.

```clarity
(contract-call? .learn2earn get-quiz-attempt u1 'ST1STUDENT...)
```

#### `get-student-profile`
Retrieve complete student profile and statistics.

```clarity
(contract-call? .learn2earn get-student-profile 'ST1STUDENT...)
```

#### `get-instructor-profile`
Get instructor profile and earnings information.

```clarity
(contract-call? .learn2earn get-instructor-profile 'ST1INSTRUCTOR...)
```

#### `get-platform-treasury`
Check current platform treasury balance.

```clarity
(contract-call? .learn2earn get-platform-treasury)
```

### ⚙️ Administration

#### `update-base-reward`
Update the base reward amount (owner only).

```clarity
(contract-call? .learn2earn update-base-reward u2000)
```

#### `withdraw-treasury`
Withdraw funds from platform treasury (owner only).

```clarity
(contract-call? .learn2earn withdraw-treasury u5000)
```

## 📊 Data Structures

### Course
```clarity
{
  title: (string-ascii 100),
  description: (string-ascii 500),
  creator: principal,
  reward-amount: uint,
  difficulty-level: uint,
  is-active: bool,
  created-at: uint,
  total-enrolled: uint,
  completion-rate: uint
}
```

### Lesson
```clarity
{
  course-id: uint,
  title: (string-ascii 100),
  content-hash: (buff 32),
  reward-points: uint,
  order-index: uint,
  is-active: bool
}
```

### Quiz
```clarity
{
  lesson-id: uint,
  question-hash: (buff 32),
  correct-answer-hash: (buff 32),
  reward-points: uint,
  passing-score: uint,
  is-active: bool
}
```

### Student Profile
```clarity
{
  total-points: uint,
  courses-completed: uint,
  total-earned: uint,
  level: uint,
  badges: (list 10 (string-ascii 20)),
  joined-at: uint
}
```

### Instructor Profile
```clarity
{
  courses-created: uint,
  total-students: uint,
  rating: uint,
  earnings: uint,
  is-verified: bool,
  joined-at: uint
}
```

## 🔢 Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Unauthorized access
- `u103`: Resource already exists
- `u104`: Invalid input parameters
- `u105`: Course/lesson inactive
- `u106`: Insufficient balance
- `u107`: Not enrolled in course
- `u108`: Already completed
- `u109`: Quiz failed

## 🎯 Reward System

### Base Rewards
- **Default Base Reward**: 1,000 points
- **Difficulty Multiplier**: `base_reward × (1 + difficulty/10)`
- **Lesson Completion**: Instructor-defined points
- **Quiz Success**: Instructor-defined points

### Revenue Distribution
- **Student**: 90% of course completion reward
- **Instructor**: 10% of course completion reward  
- **Platform**: 5% treasury fee

### Difficulty Scaling
| Level | Multiplier | Example Reward |
|-------|------------|----------------|
| 1     | 1.1x       | 1,100 points   |
| 5     | 1.5x       | 1,500 points   |
| 10    | 2.0x       | 2,000 points   |

## 🛠️ Development

### Testing

```bash
clarinet test
```

### Console Testing

```bash
clarinet console
```

### Local Development

```bash
clarinet integrate
```

## 📈 Usage Examples

### Complete Learning Flow

```clarity
;; 1. Instructor creates course
(contract-call? .learn2earn create-course 
  "DeFi Masterclass" 
  "Complete guide to decentralized finance" 
  u8)

;; 2. Add lessons to course
(contract-call? .learn2earn create-lesson 
  u1 
  "What is DeFi?" 
  0xlesson1hash... 
  u200)

;; 3. Add quiz to lesson
(contract-call? .learn2earn create-quiz 
  u1 
  0xquestion1... 
  0xcorrectanswer1... 
  u100)

;; 4. Student enrolls
(contract-call? .learn2earn enroll-course u1)

;; 5. Student starts lesson
(contract-call? .learn2earn start-lesson u1)

;; 6. Student completes lesson
(contract-call? .learn2earn complete-lesson u1)

;; 7. Student takes quiz
(contract-call? .learn2earn take-quiz u1 0xmyanswer...)

;; 8. Student completes course
(contract-call? .learn2earn complete-course u1)
```

### Instructor Revenue Example

```clarity
;; Create advanced course with higher rewards
(contract-call? .learn2earn create-course 
  "Advanced Smart Contracts" 
  "Build complex dApps with Clarity" 
  u10)  ;; Max difficulty = 2x multiplier

;; Course reward: 1,000 × 2.0 = 2,000 points
;; Instructor earns: 2,000 × 0.1 = 200 points per completion
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/advanced-quizzes`)
3. Commit your changes (`git commit -m 'Add advanced quiz features'`)
4. Push to the branch (`git push origin feature/advanced-quizzes`)
5. Open a Pull Request

## 📄 License

This project is open source and available under the MIT License.

## 🔮 Future Enhancements

- 🎆 NFT certificates for course completion
- 📁 Decentralized content storage (IPFS integration)
- 🏅 Advanced badge and achievement system
- 📈 Learning analytics and insights
- 👥 Peer-to-peer learning and study groups
- 📱 Mobile app integration
- 🌍 Multi-language support
- 🤖 AI-powered course recommendations

## 🆘 Support

For questions, issues, or contributions:
- 📚 Check the documentation
- 🐛 Report bugs via GitHub issues
- 💬 Join community discussions
- 📧 Contact the development team

---

*"Education is the most powerful weapon which you can use to change the world."* - Nelson Mandela 🌍✨
