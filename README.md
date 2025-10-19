# Language Learning App Guilt Aggregator

A psychological measurement system built on the Stacks blockchain that quantifies the emotional weight of abandoned language learning goals and unfulfilled educational commitments.

## Overview

This project implements smart contracts that track and analyze the psychological burden of ignored learning applications, specifically focusing on the gradual erosion of motivation and the mounting guilt associated with broken streak commitments.

## Architecture

### Core Components

1. **Owl Disappointment Intensity Meter Contract**
   - Measures and quantifies the increasing emotional weight of push notification messages
   - Tracks progression of disappointment as streaks approach certain doom
   - Implements psychological weight algorithms based on notification frequency and user engagement

2. **Basic Phrase Retention Decay Simulator Contract**
   - Models knowledge evaporation patterns for basic language constructs
   - Simulates retention decay curves for fundamental phrases like "Where is the library?"
   - Tracks cognitive degradation after consecutive missed learning sessions

## Features

- **Psychological Weight Tracking**: Real-time monitoring of guilt accumulation patterns
- **Streak Doom Analytics**: Predictive modeling of streak failure probability
- **Knowledge Decay Simulation**: Scientific modeling of language retention deterioration
- **Notification Sentiment Analysis**: Measurement of increasing desperation in push notifications
- **Commitment Failure Metrics**: Comprehensive tracking of broken educational promises

## Smart Contract Functionality

### Owl Disappointment Intensity Meter
- Tracks notification sentiment progression
- Calculates disappointment coefficients
- Records user interaction patterns
- Measures engagement decline rates

### Basic Phrase Retention Decay Simulator
- Models memory retention curves
- Simulates knowledge half-life calculations
- Tracks phrase accessibility degradation
- Records cognitive recall failure rates

## Technology Stack

- **Blockchain**: Stacks (STX)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Suite

## Installation & Setup

```bash
# Clone the repository
git clone https://github.com/bgshawamamohammed-coder/Language-Learning-App-Guilt-Aggregator.git
cd Language-Learning-App-Guilt-Aggregator

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
clarinet test
```

## Contract Deployment

### Testnet Deployment
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## Usage Examples

### Measuring Owl Disappointment
```clarity
(contract-call? .owl-disappointment-intensity-meter measure-notification-sadness u7 u365)
```

### Simulating Knowledge Decay
```clarity
(contract-call? .basic-phrase-retention-decay-simulator calculate-retention-loss u3 "Where is the library?")
```

## Psychological Metrics

### Guilt Accumulation Formula
```
Guilt Score = (Missed Days × Streak Length × Notification Frequency) / User Engagement Rate
```

### Knowledge Decay Algorithm
```
Retention Rate = Base Knowledge × e^(-λt)
where λ = decay constant, t = time since last interaction
```

## Development

### Project Structure
```
Language-Learning-App-Guilt-Aggregator/
├── contracts/
│   ├── owl-disappointment-intensity-meter.clar
│   └── basic-phrase-retention-decay-simulator.clar
├── tests/
├── settings/
└── Clarinet.toml
```

### Testing
Run comprehensive test suite:
```bash
clarinet test
```

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-guilt-metric`)
3. Commit changes (`git commit -m 'Add psychological weight calculator'`)
4. Push to branch (`git push origin feature/amazing-guilt-metric`)
5. Open Pull Request

## Research Background

This project is based on extensive research into:
- Educational psychology and motivation theory
- Gamification failure patterns
- Digital habit formation and abandonment
- Cognitive load theory in language acquisition
- Behavioral economics of commitment devices

## Ethical Considerations

While this project measures psychological states, it is designed for:
- Educational research purposes
- Understanding user behavior patterns
- Improving learning application design
- Academic study of digital motivation

## License

MIT License - See LICENSE file for details

## Acknowledgments

- Duolingo owl for inspiration
- Forgotten language learners worldwide
- The psychology of unfulfilled educational commitments
- Blockchain technology for immutable guilt records

## Support

For questions, issues, or existential crises about abandoned language learning goals:
- Open an issue on GitHub
- Contact: bgshawamamohammed-coder@users.noreply.github.com

---

*"In the grand theater of digital education, we measure not just what we learn, but what we fail to learn, and the weight of that failure upon our digital souls."*