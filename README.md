# Time-Block-Jenga-Stability-Analyzer

> Rates how many 'just a quick tweak' moves your schedule can survive

## Overview

The Time-Block-Jenga-Stability-Analyzer is a smart contract system built on the Stacks blockchain that helps users assess the fragility of their time schedules. Just like a game of Jenga, every small change to your schedule can potentially cause the entire structure to collapse. This system quantifies the stability of your time blocks and measures how resilient your schedule is to interruptions and changes.

## Concept

Modern professionals face constant schedule disruptions - from "quick 5-minute calls" to "just one more small thing" requests. This project provides a framework for:

1. **Analyzing schedule stability** - Measuring how many micro-adjustments your calendar can handle before breaking down
2. **Quantifying context-switch risk** - Scoring the turbulence caused by each interruption
3. **Evaluating buffer strategy** - Assessing your courage to leave intentional gaps in your schedule

## Smart Contracts

### 1. Context-Switch-Turbulence-Meter

**Purpose**: Scores risk of collapse after each micro-interruption

This contract tracks and evaluates the impact of context switches on your productivity. Each interruption creates turbulence in your workflow, and this contract calculates:
- Turbulence scores for individual interruptions
- Cumulative turbulence levels over time
- Risk thresholds that indicate when your schedule is near collapse
- Recovery metrics showing how long it takes to stabilize after disruptions

**Key Features**:
- Record context switches with timestamps and severity levels
- Calculate turbulence scores based on interruption frequency and intensity
- Track user-specific turbulence patterns
- Generate stability ratings and warnings

### 2. Buffer-Bravery-Index

**Purpose**: Quantifies your willingness to leave white space unfilled

This contract measures how well you maintain protective buffers in your schedule. It rewards users who resist the temptation to fill every available minute and tracks:
- Buffer zones (intentional empty spaces) in schedules
- Bravery scores for maintaining gaps despite pressure
- Long-term buffer maintenance patterns
- Correlation between buffer sizes and overall stability

**Key Features**:
- Define and track buffer periods
- Calculate bravery scores based on buffer preservation
- Compare buffer strategies across time periods
- Reward consistent buffer maintenance

## Technical Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Development Tool**: Clarinet
- **Testing**: Clarinet test suite

## Project Structure

```
Time-Block-Jenga-Stability-Analyzer/
├── contracts/
│   ├── context-switch-turbulence-meter.clar
│   └── buffer-bravery-index.clar
├── tests/
│   ├── context-switch-turbulence-meter.test.ts
│   └── buffer-bravery-index.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for running tests)
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Time-Block-Jenga-Stability-Analyzer

# Check contracts syntax
clarinet check

# Run tests
clarinet test
```

### Usage

1. **Recording Context Switches**: Use the turbulence meter contract to log each interruption
2. **Defining Buffers**: Set up your intentional schedule gaps using the buffer-bravery-index
3. **Monitoring Stability**: Regularly check your stability scores and adjust accordingly
4. **Building Resilience**: Use insights to design more stable schedules

## Development

### Running Checks

```bash
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Deploying

Deployment configurations for different networks are available in the `settings/` directory.

## Contract Interactions

### Context-Switch-Turbulence-Meter

```clarity
;; Record a context switch
(contract-call? .context-switch-turbulence-meter record-switch severity-level)

;; Get turbulence score
(contract-call? .context-switch-turbulence-meter get-turbulence-score user-principal)
```

### Buffer-Bravery-Index

```clarity
;; Register a buffer period
(contract-call? .buffer-bravery-index create-buffer duration)

;; Check bravery score
(contract-call? .buffer-bravery-index get-bravery-score user-principal)
```

## Use Cases

- **Individual Productivity**: Track your own schedule resilience
- **Team Management**: Compare stability across team members
- **Time Management Coaching**: Provide data-driven insights
- **Productivity Research**: Study patterns in schedule management

## Contributing

Contributions are welcome! Please follow standard Git workflow:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

MIT License

## Contact

For questions, issues, or suggestions, please open an issue on GitHub.

---

*Remember: A well-structured schedule, like a well-played Jenga game, requires strategy, patience, and knowing when to say "no" to that one more block.*
