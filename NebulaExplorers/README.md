# Nebula Explorers 

##  Mission Brief

Nebula Explorers is a groundbreaking decentralized space exploration game built on the Stacks blockchain. Players become intrepid space explorers navigating dangerous cosmic anomalies, discovering safe routes through stellar phenomena, and earning valuable STX rewards for successful missions.

##  Gameplay Overview

### Mission Phases

1. **Anomaly Discovery**: Mission leads identify new cosmic anomalies with hidden safe routes
2. **Exploration**: Brave explorers attempt to navigate the anomaly using their calculated routes
3. **Anomaly Closure**: When the mission window ends, the anomaly is sealed
4. **Route Validation**: Navigation routes are validated against the safe passage
5. **Reward Distribution**: Successful navigators collect their earned STX rewards

##  Core Features

- **Decentralized Space Station**: Fully autonomous mission control on-chain
- **Explorer Logs**: Comprehensive tracking of all missions and achievements
- **Reward Cache System**: Automated distribution of navigation rewards
- **Success Chains**: Build impressive streaks of successful missions
- **Mission Commander Controls**: Emergency protocols and station management

##  Contract Architecture

### Global State
- `next-anomaly-id`: Sequential anomaly identifier
- `station-deposit`: Required STX for mission participation (default: 1 STX)
- `station-reserves`: Total STX held in the station contract

### Data Structures
- **anomaly-records**: Complete anomaly information and status
- **explorer-routes**: Individual navigation attempts per explorer
- **anomaly-navigators**: Successful explorers for each anomaly
- **explorer-logs**: Lifetime statistics and achievements

##  Primary Functions

### Mission Control
```clarity
(discover-anomaly 
  (stellar-coordinates (string-ascii 200)) 
  (safe-route (string-ascii 100)) 
  (mission-blocks uint))
```
Register a new cosmic anomaly with coordinates and safe navigation route.

### Explorer Operations
```clarity
(explore-anomaly 
  (anomaly-id uint) 
  (navigation-route (string-ascii 100)))
```
Submit your calculated route to navigate the anomaly.

```clarity
(collect-rewards (anomaly-id uint))
```
Claim your earned rewards after successful navigation.

### Mission Lifecycle
```clarity
(close-anomaly (anomaly-id uint))
(catalogue-anomaly (anomaly-id uint))
(validate-route (anomaly-id uint) (explorer principal))
```

## 🔒 Security Protocols

- Principal-based mission authorization
- Block-height validated mission windows
- Duplicate exploration prevention
- Reward claim verification system
- Commander-only emergency overrides

## 💰 Economic Model

- **Station Deposit**: 1 STX (configurable by Commander)
- **Reward Distribution**: 50% of total cache split among successful navigators
- **Station Reserves**: Remaining funds for station operations

## 🚀 Quick Start Guide

### Prerequisites
- Stacks wallet (Hiro, Xverse, or compatible)
- STX tokens for mission deposits
- Clarity development environment (optional)

### Contract Deployment
```bash
clarinet contract deploy nebula-explorers
```

### Example Missions
```clarity
;; Discover a new anomaly
(contract-call? .nebula-explorers discover-anomaly 
  "SECTOR-7G NEBULA CLUSTER GAMMA" 
  "THETA-OMEGA-DELTA" 
  u2000)

;; Explore the anomaly
(contract-call? .nebula-explorers explore-anomaly 
  u1 
  "THETA-OMEGA-DELTA")
```

## 📊 Explorer Statistics

Monitor your space career:
- **Missions Taken**: Total exploration attempts
- **Missions Completed**: Successfully navigated anomalies
- **Total Rewards**: Lifetime STX earnings
- **Success Chain**: Current consecutive successes
- **Record Chain**: Longest success streak achieved

## 🔍 Query Functions

Access mission data without transactions:
- `get-anomaly-record`: Full anomaly details
- `get-anomaly-data`: Public anomaly information
- `get-explorer-route`: Check your navigation attempt
- `get-explorer-log`: View your complete mission history
- `is-anomaly-open`: Check if anomaly accepts explorers
- `can-collect-rewards`: Verify reward eligibility

## 🎯 Strategy Tips

1. **Study Coordinates Carefully**: Analyze stellar patterns before navigation
2. **Time Your Missions**: Submit routes before the return-block deadline
3. **Build Your Reputation**: Maintain success chains for prestige
4. **Calculate Wisely**: Balance risk vs reward on anomaly difficulty

## ⚠️ Error Reference

| Code | Description |
|------|-------------|
| u100 | Commander-only function |
| u101 | Anomaly not found in records |
| u102 | Already explored this anomaly |
| u103 | Anomaly is closed |
| u104 | Insufficient fuel (STX) |
| u105 | Anomaly not closed yet |
| u400-u407 | Validation and system errors |

## 📈 Leaderboard Metrics

Explorers are ranked by:
- Total successful navigations
- Current success chain length
- Total rewards collected
- Mission completion rate
- Record chain achievement

## 🛠️ Development

### Testing
```bash
clarinet test
```

### Integration
```typescript
import { NebulaExplorersContract } from './contracts';

const anomaly = await contract.discoverAnomaly(
  coordinates,
  safeRoute,
  duration
);
```

## 📝 License

MIT License - Fork and create your own space exploration experiences!

## 🤝 Contributing

We welcome contributions from the cosmic community:
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/hyperdrive-boost`)
3. Test with Clarinet
4. Submit a pull request with detailed description

## 🆘 Support Channels

- **GitHub Issues**: Bug reports and feature requests
- **Discord**: Join the explorer community
- **Documentation**: Complete API and game mechanics guide

## 🌟 Roadmap

### Phase 1 (Current)
- ✅ Core anomaly exploration mechanics
- ✅ Reward distribution system
- ✅ Explorer statistics tracking

### Phase 2
- 🔲 Multi-anomaly expeditions
- 🔲 Explorer guilds and team missions
- 🔲 Rare cosmic artifact NFTs
- 🔲 Dynamic difficulty scaling

### Phase 3
- 🔲 Cross-chain space bridges
- 🔲 Advanced ranking systems
- 🔲 Mission marketplace
- 🔲 Procedurally generated anomalies

##  Branding Assets

Download official logos, color schemes, and promotional materials from our brand kit repository.
