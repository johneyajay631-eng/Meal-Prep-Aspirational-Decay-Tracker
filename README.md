# Meal-Prep-Aspirational-Decay-Tracker

A blockchain-based system that observes how 12 planned meals become 3 salads and a DoorDash confession.

## Overview

The Meal-Prep-Aspirational-Decay-Tracker is a smart contract project built on the Stacks blockchain using Clarity. This system provides a humorous yet practical approach to tracking meal preparation plans and their inevitable decay into reality.

## Description

Observes how 12 planned meals become 3 salads and a DoorDash confession. This project leverages blockchain technology to create an immutable record of meal prep aspirations and their outcomes.

## Smart Contracts

### tupperware-ecosystem-drift-analyzer

Models population loss of matching lids over time. This contract tracks the mysterious phenomenon where Tupperware lids seem to vanish into another dimension, leaving containers orphaned and meal prep efforts compromised.

**Key Features:**
- Track Tupperware container and lid inventory
- Monitor matching pairs over time
- Calculate drift percentages and loss rates
- Generate reports on ecosystem health

### spice-jar-usage-anachronism-detector

Flags ingredients bought for 'one recipe' in 2018 still waiting for act two. This contract identifies those optimistic spice purchases that have been sitting in your pantry, patiently waiting for their second chance at culinary glory.

**Key Features:**
- Register spice jar purchases with dates
- Track usage frequency
- Detect anachronistic ingredients (unused for extended periods)
- Flag items purchased years ago with single-use history

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Node.js](https://nodejs.org/) - JavaScript runtime
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/johneyajay631-eng/Meal-Prep-Aspirational-Decay-Tracker.git
cd Meal-Prep-Aspirational-Decay-Tracker
```

2. Install dependencies:
```bash
npm install
```

### Running Tests

```bash
clarinet test
```

### Checking Contracts

```bash
clarinet check
```

## Project Structure

```
Meal-Prep-Aspirational-Decay-Tracker/
├── contracts/
│   ├── tupperware-ecosystem-drift-analyzer.clar
│   └── spice-jar-usage-anachronism-detector.clar
├── tests/
│   ├── tupperware-ecosystem-drift-analyzer.test.ts
│   └── spice-jar-usage-anachronism-detector.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Use Cases

1. **Meal Prep Tracking**: Monitor your weekly meal prep plans vs. actual outcomes
2. **Kitchen Inventory Management**: Keep track of Tupperware and spice jar collections
3. **Culinary Reality Check**: Get honest feedback about your cooking habits
4. **Ingredient Accountability**: Know exactly which expensive spices are gathering dust

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License.

## Contact

Project Link: [https://github.com/johneyajay631-eng/Meal-Prep-Aspirational-Decay-Tracker](https://github.com/johneyajay631-eng/Meal-Prep-Aspirational-Decay-Tracker)

## Acknowledgments

- Built with Clarinet
- Powered by Stacks blockchain
- Inspired by the eternal struggle between meal prep aspirations and reality
