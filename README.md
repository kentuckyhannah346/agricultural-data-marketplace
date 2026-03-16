
## Overview

This smart contract creates a decentralized marketplace where farmers can securely list and sell anonymized agricultural data. Researchers and agricultural institutions can purchase this data for analysis, improving farming techniques, crop predictions, and agricultural research globally.

## Core Features

### For Farmers (Data Providers)
- Register as verified data providers
- List anonymized crop datasets with metadata
- Set pricing for data access
- Receive payments automatically upon data purchases
- Track sales and earnings
- Update or delist datasets

### For Researchers (Data Buyers)
- Browse available agricultural datasets
- Purchase data access with STX tokens
- Rate and review purchased datasets
- Access purchase history
- Request specific data types

### Marketplace Management
- Provider reputation system based on data quality ratings
- Escrow mechanism for secure transactions
- Data category classification
- Time-based data validity
- Dispute resolution through admin oversight

## Data Types Supported

- Soil composition and health metrics
- Crop yield statistics
- Weather impact data
- Irrigation patterns
- Pest and disease occurrence
- Fertilizer usage patterns
- Harvest timing data
- Seasonal performance metrics

## How It Works

1. **Registration**: Farmers register as data providers with profile information
2. **Data Listing**: Providers create listings with anonymized data references and pricing
3. **Discovery**: Researchers browse listings by category, price, and ratings
4. **Purchase**: Buyers purchase access to datasets with STX tokens
5. **Delivery**: Payment is held in escrow until data access is confirmed
6. **Rating**: Buyers rate data quality, affecting provider reputation
7. **Earnings**: Providers can withdraw accumulated earnings

## Security & Privacy

- All personal farmer information remains anonymous
- Only aggregated and anonymized crop data is shared
- Blockchain immutability ensures data provenance
- Smart contract escrow protects both parties
- Admin controls for dispute resolution

## Technical Details

- Built with Clarity smart contract language
- Deployed on Stacks blockchain
- Uses STX for payments
- NFT-style access tokens for purchased data

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation
```bash
clarinet check
npm install
```

### Testing
```bash
clarinet test
```

## Contract Functions

### Provider Functions
- `register-provider`: Register as data provider
- `create-listing`: List new dataset
- `update-listing-price`: Modify dataset pricing
- `delist-data`: Remove dataset from marketplace
- `withdraw-earnings`: Withdraw accumulated funds

### Buyer Functions
- `purchase-data`: Buy access to dataset
- `rate-data`: Rate purchased dataset quality
- `get-purchase-history`: View past purchases

### Read-Only Functions
- `get-provider-info`: Retrieve provider details
- `get-listing-details`: View dataset information
- `get-provider-rating`: Check provider reputation
- `get-active-listings`: Browse available datasets
- `get-buyer-purchases`: Check purchase history

## License

MIT License

## Contributing

Agricultural data standardization and quality metrics are continuously evolving. Contributions to improve data categorization and validation are welcome.
