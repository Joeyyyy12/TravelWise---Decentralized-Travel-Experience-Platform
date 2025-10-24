# TravelWise - Decentralized Travel Experience Platform

[![Clarity](https://img.shields.io/badge/Clarity-Smart%20Contract-5546FF)](https://clarity-lang.org/)
[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-5546FF)](https://www.stacks.co/)

A comprehensive blockchain-based travel platform that tracks journeys, rewards exploration, and builds vibrant traveler communities through tokenized incentives.

## 🌍 Overview

TravelWise revolutionizes travel documentation and community building by providing a decentralized platform where travelers can:
- Log and share travel experiences
- Create comprehensive travel guides
- Discover hidden local gems
- Write detailed destination reviews
- Maintain digital travel journals
- Earn tokens for contributions
- Build reputation as experienced travelers

## 🎯 Key Features

### 📝 Travel Trip Logging
Log complete travel experiences including:
- Destination details and duration
- Budget tracking
- Trip ratings and highlights
- Challenges faced
- Travel companions
- Photo hashes for memories

### 📚 Travel Guide Creation
Create detailed guides featuring:
- Comprehensive destination information
- Travel tips and recommendations
- Budget estimates
- Best time to visit
- Difficulty ratings
- Recommended duration

### 🔍 Local Discovery Sharing
Share hidden gems with the community:
- Restaurants and cafes
- Attractions and activities
- Accommodations
- Cost ranges and ratings
- Location details

### ⭐ Review System
Comprehensive multi-dimensional reviews:
- Overall destination rating (1-5 stars)
- Accommodation quality
- Transportation options
- Food experiences
- Activities available
- Seasonal information
- Return likelihood

### 📖 Travel Journals
Daily travel documentation:
- Current location tracking
- Daily activities
- Cultural observations
- Local interactions
- Memorable moments
- Expense tracking
- Weather and mood ratings

## 💰 Token Economics

### TravelWise Journey Token (TJT)

**Token Details:**
- **Name:** TravelWise Journey Token
- **Symbol:** TJT
- **Decimals:** 6
- **Max Supply:** 1,400,000 TJT

### Reward Structure

| Activity | Reward Amount | Description |
|----------|---------------|-------------|
| **Destination Visit** | 55 TJT | Logging a completed trip |
| **Travel Guide** | 70 TJT | Creating a comprehensive guide |
| **Experience Share** | 45 TJT | Writing a destination review |
| **Local Discovery** | 90 TJT | Sharing hidden local finds |
| **Travel Mentor** | 80 TJT | Reserved for mentorship activities |
| **High-Rated Trip** | 25 TJT | Bonus for trips rated 8+ |
| **Travel Journal** | 12 TJT | Daily journal entries |

## 🏗️ Contract Architecture

### Data Structures

#### Traveler Profiles
Tracks comprehensive traveler information:
- Username and travel style
- Experience level (1-10)
- Statistics (destinations visited, trips completed, guides shared)
- Reputation score
- Activity timestamps

#### Destinations
Global destination registry:
- Name and country
- Destination type (city, nature, beach, mountain)
- Popularity score (1-10)
- Difficulty level (1-5)
- Best season to visit
- Average cost (1-5 scale)
- Verification status

#### Travel Trips
Individual trip records:
- Traveler and destination
- Trip title and dates
- Duration and companions
- Budget and rating
- Highlights and challenges
- Photo hashes
- Completion status

#### Travel Guides
User-generated guides:
- Author and destination
- Guide content (up to 1200 characters)
- Travel tips (up to 500 characters)
- Recommended duration
- Budget estimates
- Difficulty ratings
- Helpfulness votes
- Verification status

#### Local Discoveries
Hidden gems and local finds:
- Discoverer and destination
- Discovery details and type
- Description and location
- Cost range and ratings
- Discovery date
- Photo hashes

#### Travel Reviews
Multi-dimensional destination reviews:
- Overall and category ratings
- Detailed review text (up to 800 characters)
- Travel season
- Visit duration
- Return likelihood

#### Travel Journals
Daily travel logs:
- Current location
- Daily activities (up to 400 characters)
- Cultural observations
- Local interactions
- Memorable moments
- Expenses and weather
- Mood ratings

## 🚀 Usage Guide

### For Travelers

#### 1. Register and Set Profile
```clarity
(contract-call? .travelwise update-traveler-username "YourUsername")
```

#### 2. Log a Travel Trip
```clarity
(contract-call? .travelwise log-travel-trip 
  u1                                    ;; destination-id
  "Amazing Trip to Paris"               ;; trip-title
  u7                                    ;; duration-days
  u2                                    ;; travel-companions
  u2500                                 ;; budget-spent
  u9                                    ;; trip-rating (1-10)
  "Eiffel Tower at sunset was magical" ;; highlights
  "Language barrier in restaurants"    ;; challenges
)
```

#### 3. Create a Travel Guide
```clarity
(contract-call? .travelwise create-travel-guide
  u1                                         ;; destination-id
  "Complete Guide to Paris on a Budget"     ;; guide-title
  "Paris offers incredible experiences..."  ;; guide-content (up to 1200 chars)
  "Use metro passes, eat at local cafes..." ;; travel-tips (up to 500 chars)
  u5                                         ;; recommended-duration (days)
  u150                                       ;; budget-estimate (per day)
  "spring"                                   ;; best-time-to-visit
  u3                                         ;; difficulty-rating (1-5)
)
```

#### 4. Share Local Discoveries
```clarity
(contract-call? .travelwise share-local-discovery
  u1                                    ;; destination-id
  "Le Petit Cafe"                       ;; discovery-name
  "restaurant"                          ;; discovery-type
  "Authentic French cuisine..."         ;; description
  "15 Rue de la Paix, Montmartre"      ;; location-details
  u2                                    ;; cost-range (1-5)
  u9                                    ;; recommendation-score (1-10)
)
```

#### 5. Write Travel Reviews
```clarity
(contract-call? .travelwise write-travel-review
  u1                                    ;; destination-id
  u5                                    ;; overall-rating (1-5)
  u4                                    ;; accommodation-rating
  u5                                    ;; transport-rating
  u5                                    ;; food-rating
  u4                                    ;; activities-rating
  "Paris exceeded expectations..."      ;; review-text
  "spring"                              ;; travel-season
  u7                                    ;; visited-duration (days)
  true                                  ;; would-return
)
```

#### 6. Log Travel Journals
```clarity
(contract-call? .travelwise log-travel-journal
  "Paris, France"                       ;; current-location
  "Visited Louvre, walked along Seine"  ;; daily-activities
  "French cafe culture is fascinating"   ;; cultural-observations
  "Had great chat with cafe owner"      ;; local-interactions
  "Sunset at Sacre-Coeur was magical"  ;; memorable-moments
  u85                                   ;; expenses
  "sunny"                               ;; weather
  u9                                    ;; mood-rating (1-10)
)
```

### For Administrators

#### Add Destinations
```clarity
(contract-call? .travelwise add-destination
  "Paris"           ;; name
  "France"          ;; country
  "city"            ;; destination-type
  u10               ;; popularity-score (1-10)
  u3                ;; difficulty-level (1-5)
  "spring"          ;; best-season
  u4                ;; average-cost (1-5)
)
```

#### Verify Destinations
```clarity
(contract-call? .travelwise verify-destination u1)
```

## 📊 Read-Only Functions

Query contract data without transactions:

```clarity
;; Get traveler profile
(contract-call? .travelwise get-traveler-profile 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get destination info
(contract-call? .travelwise get-destination u1)

;; Get travel trip
(contract-call? .travelwise get-travel-trip u1)

;; Get travel guide
(contract-call? .travelwise get-travel-guide u1)

;; Get local discovery
(contract-call? .travelwise get-local-discovery u1)

;; Get travel review
(contract-call? .travelwise get-travel-review u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get travel journal
(contract-call? .travelwise get-travel-journal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000)

;; Get token balance
(contract-call? .travelwise get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🎮 Gamification & Reputation System

### Experience Levels
Travelers progress through levels based on activities:
- Starting level: 1
- Increases with trips logged
- Higher levels unlock additional features

### Reputation Score
Build reputation through contributions:
- Starting score: 100
- Trip logging: +10 points
- High-rated trips: +10 bonus points
- Guide creation: +20 points (requires 150+ reputation)
- Local discovery: +15 points
- Review writing: +8 points
- Journal entries: +3 points

### Travel Styles
Profile customization with travel preferences:
- Budget traveler
- Luxury explorer
- Adventure seeker
- Cultural enthusiast

## 🔒 Security Features

### Input Validation
- String length checks
- Rating range validation (1-5 or 1-10)
- Budget and cost range validation
- Required field checks

### Authorization
- Owner-only admin functions
- Traveler-specific profile updates
- Reputation requirements for guide creation
- One review per destination per user

### Error Handling
Comprehensive error codes:
- `u100`: Owner only
- `u101`: Not found
- `u102`: Already exists
- `u103`: Unauthorized
- `u104`: Invalid input
- `u105`: Insufficient tokens
- `u106`: Trip not active
- `u107`: Invalid rating

## 🛠️ Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Stacks blockchain understanding
- Clarity programming knowledge

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## 📈 Future Enhancements

- **Travel Buddy Matching**: Connect travelers with similar interests
- **NFT Integration**: Mint destination achievement NFTs
- **DAO Governance**: Community voting on platform features
- **Staking Mechanism**: Stake tokens for premium features
- **Cross-Chain Integration**: Multi-blockchain support
- **AI Recommendations**: Personalized travel suggestions
- **Social Features**: Following, messaging, group trips
- **Verification System**: Community-based content verification

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Submit a pull request with detailed description

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.

## 📞 Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Join our community Discord
- Follow us on Twitter

---

**Happy Traveling! 🌏✈️🗺️**
