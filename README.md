# purescript-markgraf-react

Markgraf films in your React app, from PureScript. It's a binding to `@markgrafhq/markgraf-react`'s `useMarkgraf` hook.

```purescript
import Markgraf.React (Film(..), dark, useMarkgraf, withoutBounce)
import Markgraf.React.Stylesheet (installStylesheet)

mkPlayer :: Component { source :: String }
mkPlayer = do
  installStylesheet
  component "Player" \{ source } -> React.do
    film <- useMarkgraf (Film source) { theme: dark, hover: true }
    pure $ div {}
      [ div { style: css { position: "relative" } }
          [ canvas { ref: reactRef film.elementRef } [], film.viewLayer ]
      , button { onClick: film.playNext { duration: Seconds 0.8, easing: withoutBounce } } [ text "next" ]
      , text (if film.ready then "ready" else "loading")
      ]
```

The hook re-renders on every frame, so `film.time`, `film.keyframe` and `film.playing` are always current.
The controls (`pause`, `seekStep`, `playToStep`, `onStepEnter`, `nodeAt`, …) always talk to the player that's mounted right now, so it's fine to keep the record around in a ref and call them later.

A few things worth knowing:

- Options are all optional. Pass any of `theme`, `transparent`, `hover`, `paused`, `nodeViews`, `font`, `colors`. Same for playback options on `playWith`, `playNext`, `playToStep` and friends.
- Times are `Seconds`, ids and names are newtypes (`StepName`, `CueId`, `NodeId`, `SceneName`), so you can't pass a step name where a box is meant.
- `cues` is an `Array Cue`, either a `Step` or a `TokenLine`.
- `nodeAt { clientX, clientY }` tells you which box is under a mouse event, if there is one.
- Change the `Film` and the player gets torn down and mounted again. If you want it to keep playing while the source changes underneath, hold on to the first source yourself.

## Getting it

You need React 18+ and the npm package:

```bash
bun add @markgrafhq/markgraf-react react react-dom
```

`installStylesheet` puts Markgraf's CSS in the page's head once. It imports the CSS as text, so your bundler has to support that. `bun build` does.
