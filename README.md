# Custom Mechanical Keyboard Firmware Yak Shave

A Clarity smart contract system designed to track and manage the endless journey of custom mechanical keyboard firmware development - because sometimes the best code is the code that reminds you when you've gone too far down the rabbit hole.

## Overview

This project implements a decentralized tracking system for mechanical keyboard enthusiasts who started with a simple goal (putting Ctrl in a better spot) and ended up creating a Turing-complete macro language that nobody will use. The smart contracts monitor your development priorities and provide gentle (or not-so-gentle) reminders about productivity.

## Project Description

**Began wanting Ctrl in better spot, ended with Turing-complete macro language nobody will use.**

This system consists of two primary smart contracts that help keyboard firmware developers maintain sanity and perspective:

### Contracts

#### 1. Keymap Revision Infinity Detector
Alerts when you've spent more time configuring keys than actually typing words. This contract tracks keymap configuration sessions and compares them against actual productive typing time, providing alerts when the ratio becomes concerning.

**Features:**
- Session tracking for keymap configuration time
- Productivity metrics based on actual typing output
- Automated alerts when configuration time exceeds productive use
- Historical data analysis for long-term trends
- Threshold management for alert sensitivity

#### 2. LED Animation Priority Inversion
Measures RGB underglow development time vs. actual productivity feature implementation. Because let's be honest - RGB lighting is fun, but it won't write your code for you.

**Features:**
- Separate time tracking for aesthetic vs. functional development
- Priority scoring system for feature categorization
- Development time ratio analysis
- Milestone tracking for actual productivity features
- Recommendations engine for balanced development

## Architecture

The smart contracts are built using Clarity, Stacks blockchain's smart contract language, ensuring:
- Decidability: All contracts are guaranteed to terminate
- Type safety: Strong typing prevents runtime errors
- Transparency: All logic is auditable and predictable
- Immutability: Once deployed, contract behavior is fixed

Both contracts operate independently without cross-contract calls or trait dependencies, maintaining simplicity and gas efficiency.

## Use Cases

### For Keyboard Enthusiasts
- Track time spent tweaking firmware vs. actual usage
- Get objective data about your development priorities
- Set goals for balanced feature development
- Share metrics with the community

### For Development Teams
- Monitor resource allocation in peripheral projects
- Identify scope creep early
- Maintain focus on core functionality
- Document the evolution of feature priorities

### For Productivity Hackers
- Quantify the time investment in tools vs. output
- Create accountability systems for side projects
- Analyze the ROI of customization work
- Build habits around efficient tool development

## Technical Stack

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing**: Clarinet test framework
- **Deployment**: Stacks mainnet ready

## Data Types

The contracts utilize Clarity's native data types including:
- `uint`: For time tracking and metrics
- `bool`: For status flags and alerts
- `principal`: For user identification
- `string-ascii`: For labels and descriptions
- Maps and lists for data storage

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js environment
- Stacks wallet for deployment

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd Custom-Mechanical-Keyboard-Firmware-Yak-Shave
```

2. Install dependencies
```bash
npm install
```

3. Check contracts
```bash
clarinet check
```

4. Run tests
```bash
clarinet test
```

### Development

The project follows a standard Clarinet structure:
```
├── contracts/          # Clarity smart contracts
├── tests/             # Contract tests
├── settings/          # Network configurations
└── Clarinet.toml      # Project configuration
```

## Contract Deployment

Contracts can be deployed to:
- **Devnet**: Local development network
- **Testnet**: Stacks testnet for testing
- **Mainnet**: Production Stacks blockchain

## Contributing

Contributions are welcome! Whether you're adding features, fixing bugs, or improving documentation, please feel free to submit a pull request.

## Philosophy

This project embraces the journey of yak shaving - those moments when a simple task spirals into an elaborate project. Instead of fighting it, we've built a system to track it, learn from it, and maybe, just maybe, laugh about it.

Remember: The best keyboard is the one you actually use, not the one you're still programming.

## License

MIT License - Feel free to use this system to track your own descent into keyboard firmware madness.

## Acknowledgments

- To all keyboard enthusiasts who've spent hours configuring macros they'll never use
- To the RGB lighting that makes our keyboards beautiful but not necessarily more functional
- To the concept of "good enough" which this project actively challenges

---

*Built with Clarity, powered by excessive attention to detail, and maintained by people who understand that sometimes the tool-building is the actual hobby.*
