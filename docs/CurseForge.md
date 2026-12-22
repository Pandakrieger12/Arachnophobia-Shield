# Arachnophobia Shield

Reduce exposure to spider imagery and sounds in World of Warcraft Forever. Choose visual protection, sound protection, both or neither. No external application is required.

## Important technical limitation

WoW Forever currently has no supported addon API for directly replacing arbitrary creature models in the game world. Arachnophobia Shield uses graphic masks anchored to game nameplates, optional portrait covers and selective audio muting. These reduce exposure without changing combat mechanics.

Some creatures, including defeated spiders, may remain visible if the client removes their plates, stacks them or restricts their identity. Shared sound files can affect other creatures. The game continues while the screen is covered. No option guarantees complete protection.

## Testing the 1.1 beta

The beta is available separately on [GitHub](https://github.com/Pandakrieger12/Arachnophobia-Shield/releases/tag/v1.1.0-beta.1). Features below describe that beta. In-game verification is pending.

- Use **/ash setup** to configure your filters in a familiar place. No spider images or original spider recordings are used in the guide.
- Choose English, German, Simplified Chinese, Hindi, Spanish or Arabic. Try four themes including high contrast.
- Adjust the mask, choose gentle cues and bind Emergency cover in Key Bindings. Right-click the minimap button or type **/ash panic** to toggle it.
- A dead creature keeps its mask only while an anchor remains valid. Optional full-screen protection can cover an observed corpse without a plate. Use **/ash clear** to disable automatic covers.
- Automatic range uses the nameplates the game supplies. The addon never raises graphics settings by itself.

Reliable world model replacement remains our long-term goal. We will prioritize any supported replacement system Blizzard introduces and keep investigating official API changes. [Bug reports, technical suggestions and feedback](https://github.com/Pandakrieger12/Arachnophobia-Shield/issues) are welcome.
