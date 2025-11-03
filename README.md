# Food Waste Prevention

A blockchain-based platform connecting households with excess food to local shelters and food banks, incentivizing food donations through cryptocurrency rewards.

## Overview

Food Waste Prevention tackles two critical issues: reducing household food waste and addressing food insecurity. By leveraging blockchain technology, this system creates a transparent, verifiable, and rewarding ecosystem where donors can contribute excess food to those in need while earning tokens redeemable for grocery discounts.

## System Architecture

This project consists of two core smart contracts:

### 1. Donation Tracker Contract
- **Purpose**: Comprehensive logging and verification of food donations
- **Key Features**:
  - Detailed food donation records (type, quantity, expiration dates)
  - Pickup verification system for accountability
  - Donor and recipient tracking
  - Real-time donation statistics
  - Food category management (produce, dairy, proteins, grains, etc.)
  - Expiration date monitoring for food safety
  - Multi-location support for shelters and food banks

### 2. Impact Rewards Contract
- **Purpose**: Tokenized incentive system for food donors
- **Key Features**:
  - Token issuance based on pounds donated
  - Flexible redemption system for grocery discounts
  - Partner merchant integration
  - User reward balances and history
  - Tiered reward multipliers for consistent donors
  - Impact metrics tracking (pounds saved, meals provided)
  - Discount voucher management

## How It Works

1. **Donation Registration**: Household registers excess food with type, quantity, and expiration date
2. **Verification**: Donation details are logged on-chain with unique identifiers
3. **Pickup Coordination**: Shelter/food bank confirms pickup through the system
4. **Reward Issuance**: Impact-rewards contract calculates and issues tokens based on weight donated
5. **Redemption**: Donors redeem tokens for discounts at participating grocery stores
6. **Impact Tracking**: System aggregates data for environmental and social impact reporting

## Use Cases

### For Households
- Prevent food waste by donating excess to those in need
- Earn cryptocurrency rewards for social good
- Track personal donation impact over time
- Receive grocery discounts from partner stores

### For Shelters & Food Banks
- Access reliable, trackable food donations
- Verify donation authenticity and freshness
- Build relationships with consistent donors
- Generate transparent impact reports for funding

### For Grocery Stores & Merchants
- Partner with social impact program
- Attract socially-conscious customers
- Demonstrate corporate sustainability
- Access verified donation data for marketing

### For Communities
- Reduce food waste in landfills
- Address food insecurity systematically
- Create local circular food economy
- Generate environmental impact data

## Technical Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest with Clarity integration

## Benefits

### Environmental Impact
- Reduce methane emissions from food waste in landfills
- Lower carbon footprint of food production
- Promote sustainable consumption patterns

### Social Impact
- Feed families in need with quality, unexpired food
- Build community connections between donors and recipients
- Create dignified food access system (no stigma)

### Economic Impact
- Save households money through grocery discounts
- Reduce disposal costs for communities
- Create value from would-be waste

### Transparency
- All donations recorded immutably on blockchain
- Verifiable pickup confirmations prevent fraud
- Public impact metrics for accountability

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v16 or higher
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/pod778552-stack/Food-Waste-Prevention.git

# Navigate to project directory
cd Food-Waste-Prevention

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- donation-tracker.test.ts
```

## Contract Specifications

### Donation Tracker

**Data Tracked:**
- Food type and category
- Quantity (weight in pounds)
- Expiration dates
- Donor information
- Pickup location
- Verification timestamps
- Recipient organization

**Key Functions:**
- Register new donations
- Verify pickup completion
- Query donation history
- Generate statistics by location/donor
- Check food safety status

### Impact Rewards

**Token Economics:**
- 1 token = 1 pound of food donated
- Redemption rates set by partner merchants
- Bonus multipliers for frequent donors
- Tokens redeemable for:
  - Grocery discounts (5-20% off)
  - Partner store vouchers
  - Community market credits

**Key Functions:**
- Issue tokens for verified donations
- Manage user balances
- Process redemption requests
- Track partner merchant discounts
- Generate impact reports

## Food Safety Features

- Expiration date validation
- Food category-specific handling rules
- Pickup time windows for perishables
- Rejection mechanism for unsafe donations
- Donor education on food safety guidelines

## Impact Metrics

The system tracks and reports:
- Total pounds of food diverted from waste
- Estimated meals provided (1 meal = 1.2 lbs)
- CO2 emissions prevented
- Number of families served
- Geographic distribution of donations
- Donor retention and growth rates

## Security Considerations

- Only verified shelters/food banks can confirm pickups
- Donor identity privacy protected
- Food safety checks prevent harmful donations
- Token issuance requires pickup verification
- Admin functions restricted to contract deployer
- Withdrawal limits prevent token manipulation

## Partnerships

Ideal partners include:
- Local food banks and shelters
- Grocery store chains
- Community farmers markets
- Corporate social responsibility programs
- Municipal waste reduction initiatives

## Future Enhancements

- Mobile app for easy donation registration
- QR code scanning for quick pickups
- Integration with food rescue organizations
- NFT badges for milestone donors
- Multi-city expansion framework
- Real-time pickup logistics coordination
- Corporate bulk donation features
- Seasonal produce tracking

## Environmental Impact Goals

**Year 1 Targets:**
- Divert 100,000 lbs of food from landfills
- Provide 83,000+ meals to those in need
- Prevent 170+ tons of CO2 emissions
- Engage 500+ regular donor households
- Partner with 20+ local organizations

## Contributing

We welcome contributions! Please submit pull requests with:
- Clear description of changes
- Test coverage for new features
- Updated documentation
- Impact measurement considerations

## License

MIT License - see LICENSE file for details

## Contact

For questions, partnership inquiries, or support:
- Open an issue on GitHub
- Email: partners@foodwasteprevention.org
- Website: www.foodwasteprevention.org

---

**Together, we can end food waste and food insecurity.** 🥗♻️🤝
