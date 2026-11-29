# Moonlit Potion Shop

A Roblox shopkeeping game: explore Moonlit Valley, gather ingredients, brew the potion a customer requests, and serve it before their patience runs out. Earn coins and upgrade the customer lounge for more time.

## Install in Roblox Studio

1. Create a new **Baseplate** experience. Remove the default SpawnLocation if present so players spawn inside the shop. The game builds its own map at the origin; use an otherwise empty place.
2. Insert a **Script** in **ServerScriptService**, name it `PotionShop`, and replace its contents with `PotionShop.server.lua`.
3. Insert a **LocalScript** in **StarterPlayer > StarterPlayerScripts**, name it `PotionShopUI`, and replace its contents with `PotionShop.client.lua`.
4. Press **Play**. Hide the shop panel to explore, and walk close and click or tap ingredients to collect them into your inventory. Collected ingredients appear in your Roblox backpack. Equip one, return to the cauldron, hide the panel, and hold **E** to add it. Add a second ingredient the same way; then unequip any ingredient and hold **E** again to brew. The ingredients in your cauldron appear above it. Open the shop panel to serve.

## How to play

- Customers wait 240 seconds, then leave and a new customer arrives. The timer remains visible while exploring.
- Look for moonflowers in the western meadow, berries in the eastern grove, mint by the northern brook, mushrooms in the southern woods, and crystals in the southeastern hollow. The gathering areas are spread across a larger valley, and each has multiple clickable gather spots; each spot regrows after eight seconds per player.
- Open the **Recipe book** at any time to see every potion, its ingredients, and its reward. Equip and add the two ingredients shown in the order at the cauldron. Clearing returns added ingredients to your backpack; brewing consumes them, including on a wrong recipe. On touch or gamepad, use the equivalent on-screen or controller prompt. Serve the finished potion at the shop for coins.
- Spend coins on up to three lounge upgrades, each adding 20 seconds to customer patience. Your current customer gains the time immediately.
- Every player has an independent customer, inventory, coins, and gathering cooldowns. Customers are visible locally to their shopkeeper. Coins and upgrades reset when the player leaves; this version does not use DataStore.

The map is generated from Roblox parts at runtime, without external models or assets. Edit the map-building section of the server script to customize it.



