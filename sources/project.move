module basic_token::simple_token2 {
    use std::signer;
    use aptos_framework::coin::{Self, Coin, MintCapability, BurnCapability};
    use aptos_framework::string::utf8;

    /// Error codes
    const E_NOT_AUTHORIZED: u64 = 1;
    const E_INSUFFICIENT_BALANCE: u64 = 2;

    /// Token struct
    struct SimpleToken has key {}

    /// Capabilities stored under the owner's account
    struct TokenCapabilities has key {
        mint_cap: MintCapability<SimpleToken>,
        burn_cap: BurnCapability<SimpleToken>,
    }

    /// Initialize the token and store capabilities
    public entry fun initialize_token(
        owner: &signer,
        name: vector<u8>,
        symbol: vector<u8>,
        decimals: u8,
        initial_supply: u64
    ) {
        let owner_addr = signer::address_of(owner);
        
        // Initialize the coin
        let (burn_cap, freeze_cap, mint_cap) = coin::initialize<SimpleToken>(
            owner,
            utf8(name),
            utf8(symbol),
            decimals,
            true, // monitor_supply
        );

        // Destroy freeze capability as we don't need it
        coin::destroy_freeze_cap(freeze_cap);

        // Mint initial supply to owner
        if (initial_supply > 0) {
            let coins = coin::mint<SimpleToken>(initial_supply, &mint_cap);
            coin::deposit(owner_addr, coins);
        };

        // Store capabilities after minting
        move_to(owner, TokenCapabilities {
            mint_cap,
            burn_cap,
        });
    }

    /// Transfer tokens from sender to recipient
    public entry fun transfer(
        from: &signer,
        to: address,
        amount: u64
    ) {
        let coins = coin::withdraw<SimpleToken>(from, amount);
        coin::deposit(to, coins);
    }
}