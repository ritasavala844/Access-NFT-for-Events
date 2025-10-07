# 🎫 Access NFT for Events

> 🚀 A Clarity smart contract for creating event access tokens using NFTs on the Stacks blockchain

## 🌟 Overview

Access NFT for Events is a decentralized event management system that uses Non-Fungible Tokens (NFTs) as digital tickets. Event organizers can create events and mint access NFTs that serve as tickets, while attendees can purchase and use these NFTs to gain access to events.

## ✨ Features

- 🎯 **Event Creation**: Create events with custom details, pricing, and capacity limits
- 🎟️ **NFT Ticketing**: Mint unique NFTs that serve as event access tokens
- 🔐 **Access Gating**: Verify event access using NFT ownership
- 👥 **Attendee Management**: Track event registrations and check-ins
- 💰 **Payment Integration**: Built-in payment system using STX tokens
- 🛠️ **Event Management**: Update, deactivate, and manage events

## 🏗️ Contract Functions

### Event Management
- `create-event`: Create a new event with details and pricing
- `update-event-details`: Modify event information (creator only)
- `deactivate-event`: Deactivate an event (creator only)
- `get-event-info`: Retrieve event details
- `get-events-by-creator`: List events created by a specific user
- `get-active-events`: Get all currently active events

### NFT Operations
- `mint-access-nft`: Purchase an event ticket as an NFT
- `transfer`: Transfer NFT ownership
- `burn`: Destroy an NFT token
- `set-token-uri`: Update NFT metadata URI
- `get-owner`: Get NFT owner
- `get-token-uri`: Retrieve NFT metadata URI

### Access Control
- `check-in-event`: Verify access to an event
- `can-access-event`: Check if user has access to event
- `is-event-attendee`: Verify event registration

## 🚀 Usage

### Creating an Event
```clarity
(contract-call? .access-nft-for-events create-event 
    "Tech Conference 2024" 
    "Annual technology conference featuring latest trends" 
    u1000000  ;; start block
    u1100000  ;; end block
    u500      ;; max attendees
    u1000000  ;; price in microSTX
)
```

### Purchasing a Ticket
```clarity
(contract-call? .access-nft-for-events mint-access-nft 
    u1 ;; event-id
    "https://example.com/metadata/token1.json" ;; metadata URI
)
```

### Checking Into an Event
```clarity
(contract-call? .access-nft-for-events check-in-event u1)
```

## 🔧 Development Setup

### Prerequisites
- 📦 [Clarinet](https://github.com/hirosystems/clarinet) installed
- 🦀 Rust toolchain
- 📋 Node.js (for testing)

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd Access-NFT-for-Events

# Initialize Clarinet project (if not already done)
clarinet new access-nft-events
```

### Testing
```bash
# Run contract tests
clarinet test

# Check contract syntax
clarinet check

# Start local development network
clarinet integrate
```

## 📝 Contract Architecture

The contract implements the following key concepts:

### 🏛️ Data Structures
- **Events**: Store event metadata, pricing, and capacity information
- **NFTs**: Unique tokens representing event access rights  
- **Mappings**: Link tokens to events and track attendee registrations

### 🔒 Access Control
- **Owner-only functions**: Event creators can manage their events
- **Token ownership verification**: Access gates based on NFT ownership
- **Time-based validation**: Events have start and end blocks

### 💡 Core Logic
1. **Event Creation**: Organizers create events with custom parameters
2. **Ticket Purchase**: Users buy NFTs that represent event tickets
3. **Access Verification**: Contract validates NFT ownership for event access
4. **Payment Flow**: STX transfers from buyers to event creators

## 🎯 Error Codes

- `u100`: Owner only operation
- `u101`: Not token owner
- `u102`: Event not found
- `u103`: Event not active
- `u104`: No access to event
- `u105`: Event expired
- `u106`: Already registered
- `u107`: Event at full capacity
- `u108`: Invalid block range
- `u109`: Invalid max attendees
- `u110`: Event not started
- `u111`: Cannot reduce capacity below current attendees

## 🤝 Contributing

1. 🍴 Fork the repository
2. 🌱 Create a feature branch
3. 💻 Make your changes
4. ✅ Add tests
5. 📤 Submit a pull request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🔮 Future Enhancements

- 🎨 Enhanced metadata standards
- 🔄 Secondary market trading
- 📊 Analytics dashboard
- 🎪 Multi-event packages
- 🏷️ Discount codes and promotions

---

Made with ❤️ for the Stacks ecosystem
