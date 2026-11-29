# Potion Shop Simulator

A Roblox shopkeeping game: explore Moonlit Valley, gather ingredients, brew the potion a customer requests, and serve it before their patience runs out. Earn coins and upgrade the customer lounge for more time.

## Install in Roblox Studio

1. Create a new **Baseplate** experience. Remove the default SpawnLocation if present so players spawn inside the shop. The game builds its own map at the origin; use an otherwise empty place.
   In **File > Avatar Settings**, use the top-bar menu to set the avatar type to **R6 Only**.
2. Insert a **Script** in **ServerScriptService**, name it `PotionShop`, and replace its contents with `PotionShop.server.lua`.
3. Insert a **LocalScript** in **StarterPlayer > StarterPlayerScripts**, name it `PotionShopUI`, and replace its contents with `PotionShop.client.lua`.
4. Press **Play**. Explore the valley and walk close and click or tap ingredients to collect them into your inventory. Collected ingredients appear in your Roblox backpack. Equip one, return to the cauldron, and hold **E** to add it. Add a second ingredient the same way; then unequip any ingredient and hold **E** again to brew. The ingredients in your cauldron appear above it. Approach the customer and hold E to serve the potion.

## How to play

- Three customers wait in a queue. Serve the customer at the front; their 240-second patience timer starts when they reach the front. If time runs out, they leave and the next customer steps forward. The timer remains visible while exploring.
- Look for moonflowers in the western meadow, berries in the eastern grove, mint by the northern brook, mushrooms in the southern woods, and crystals in the southeastern hollow. The gathering areas are spread across a larger valley, and each has multiple clickable gather spots; each spot regrows after eight seconds per player.
- Open the **Recipe book** at any time to see every potion, its ingredients, and its reward. Equip and add the two ingredients shown in the order at the cauldron. Use the Clear ingredients button to return added ingredients to your backpack; brewing takes 30 seconds and consumes them, including on a wrong recipe. On touch or gamepad, use the equivalent on-screen or controller prompt. Approach the customer and hold E to serve the finished potion for coins.
- Visit the upgrade shop to the east and hold E near the shopkeeper to buy up to three lounge upgrades, each adding 20 seconds to customer patience. Your current customer gains the time immediately.
- Every player has an independent customer, inventory, coins, and gathering cooldowns. Customers are visible locally to their shopkeeper. Coins and upgrades reset when the player leaves; this version does not use DataStore.

The map is generated from Roblox parts at runtime, without external models or assets. Edit the map-building section of the server script to customize it.
