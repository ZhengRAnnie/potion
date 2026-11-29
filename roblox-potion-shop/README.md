# Moonlit Potion Shop — Roblox prototype

A playable shopkeeper prototype: customers request one of five potions, you choose two ingredients and brew the order, then serve the customer to earn coins. New customers arrive automatically. Each player gets their own orders and score. Recipes and rewards are checked on the server.

## Set up in Roblox Studio

1. Create a new experience using the Baseplate template.
2. In **ServerScriptService**, insert a **Script**, name it `PotionShop`, and replace its contents with `PotionShop.server.lua`.
3. In **StarterPlayer > StarterPlayerScripts**, insert a **LocalScript**, name it `PotionShopUI`, and replace its contents with `PotionShop.client.lua`.
4. Press **Play**. The server creates a simple shop and spawn point automatically. Use the on-screen ingredient buttons, then **Brew potion** and **Serve customer**.

A visible customer arrives at the counter with their order above their head, then leaves when served. Each player sees their own customer locally; orders and rewards are still checked on the server. Use **Hide shop** to see the shop more clearly. Coins reset when a player leaves. The shop parts are generated at the origin, so start with an empty baseplate. You can replace the generated shop with your own builds by editing the world-building section of the server script.
