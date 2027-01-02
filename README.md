# Dalje for iPhone

**Remember where you left off.**

Was it a playlist track 175 or 176? Which episode of *Itchy Boots* did you finish? How far into that two-hour interview you watch on YouTube did you get?

To answer these questions, Dalje keeps four bookmarks on one screen, tracking your progress across four different activities that require some kind of progress tracking/counting. You can name each one and save your progress as a number or a time. You update it yourself, so it works even when you watch on one device and listen on another.

[How to use Dalje](https://ljbuturovic.github.io/dalje/) · [Privacy](https://ljbuturovic.github.io/dalje/privacy.html) · [Build from source](BUILDING.md)

<p align="center">
  <img src="images/dalje.png" width="280" alt="Dalje showing track 175 of Rolling Stone 200, episode 168 of Itchy Boots, a podcast at 00:14 and a TV series at episode 3">
</p>

## Save your place

- **Tap the pencil** to name a bookmark and set its value.
- **Tap + or −** to move one track, episode or minute at a time. Hold to go faster.
- **Tap # or the clock** to switch units. A count of 75 becomes 01:15. Switch back and it’s still 75.

Dalje works offline and saves your bookmarks on this iPhone. No account, ads or tracking. There’s no automatic playback tracking or syncing between devices.

## About the project

Free and open source under the [MIT license](LICENSE). Built with SwiftUI for iOS 16 and later.

## How Dalje was built

Ljubomir Buturovic designed Dalje around his own listening and viewing habits. He worked with OpenAI Codex to write the SwiftUI code and documentation, then tested the app on his iPhone and refined how it felt to use. For example, testing on the phone led to stronger haptic feedback on the counter buttons.

Codemagic builds the app on a cloud Mac and uploads it to TestFlight.

[Report an issue](https://github.com/ljbuturovic/dalje/issues) · [Developer guide](BUILDING.md)
