# Halo

A weather app design for iPhone, built in SwiftUI. The sky lives in a glass ball: slide the day and it rains, swipe and one city melts into the next.

<p>
  <img src="docs/melt.gif" width="24%" alt="A sunny orb melts into a moonlit one, and night falls on the page">
  <img src="docs/rain.png" width="24%" alt="Raindrops on the glass at three in the afternoon">
  <img src="docs/week.png" width="24%" alt="Seven days, each with its own small orb">
  <img src="docs/storm.png" width="24%" alt="A thunderstorm inside the orb on Saturday">
</p>

## Run it

You need a Mac with Xcode 26 or later. Open `Halo.xcodeproj`, choose an iPhone simulator with iOS 26 or later, and press Run.

It was built with Xcode 27.3 and tested on the iPhone simulator. It hasn't been tested on a real iPhone yet. There are no packages to install.

## How it works

1. **Slide the hours** on Today. The orb goes from morning sun to rain to sunset.
2. **Push the orb.** The light inside leans with your finger and swings back.
3. **Tap the info button** for wind, UV and the chance of rain.
4. **Tap a day** in Week and its orb grows into the page.
5. **Swipe between Cities.** The orbs melt together, and the page goes dark when it's night there.

The orb is drawn live by a Metal shader. There are no videos, pictures or 3D files in it. The app compiles the shader when it starts, so you don't need Xcode's Metal add-on.

## Good to know

- **The weather is made up.** This is a design, not a forecast. It doesn't use your location or the internet.
- **To show real weather,** fill `Day.hours`, `WeekDay.all` and `City.all` from a weather service such as Apple's WeatherKit.
- **Reduce Motion** keeps the sky still.

## Make it yours

| To change | Open |
|---|---|
| How the glass, sky, rain, snow and lightning look | `Halo/Orb.shader.txt` |
| What can be in the glass | `Weather` in `Halo/MetalGlass.swift` |
| The hours of the day | `Halo/Day.swift` |
| The seven days and the day page | `Halo/WeekView.swift` |
| The cities and the swipe | `Halo/CitiesView.swift` |
| The big number and page colours | `Halo/Reading.swift` |
| App id | Replace `com.example.halo` in the target's Signing & Capabilities |

If you change `Weather` or `GlassScene`, change the matching struct in `Orb.shader.txt` too. They must have the same fields in the same order.

## If something goes wrong

- **Running on a real iPhone asks for a team:** open the project in Xcode, choose Halo, then Signing & Capabilities, and pick your team.
- **The orb is missing:** the shader has a mistake in it. In a debug build the app stops and Xcode shows the line.

## Licence

Free to use in your own personal and commercial apps. Please don't resell or republish the kit itself. See [LICENSE](LICENSE).
