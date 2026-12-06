-- | A Markgraf film in a React component: `useMarkgraf` mounts a player on a canvas and hands
-- | back what it is showing, re-rendering on every frame, with the controls to drive it.
-- |
-- | ```purescript
-- | film <- useMarkgraf (Film source) { theme: dark, hover: true }
-- | pure $ div { style: css { position: "relative" } }
-- |   [ canvas { ref: reactRef film.elementRef }, film.viewLayer ]
-- | ```
module Markgraf.React
  ( useMarkgraf
  , UseMarkgraf
  , module Markgraf.React.Player
  , module Markgraf.React.Types
  ) where

import Prelude

import Effect.Uncurried (EffectFn2, runEffectFn2)
import Markgraf.React.Player (Markgraf, Playback)
import Markgraf.React.Player as Player
import Markgraf.React.Types (Arrival, Bounce(..), ClientPoint, Color(..), CompleteEvent, Cue(..), CueId(..), CueKind, Direction, Easing, Film(..), Font, Line(..), MarkgrafOptions, NodeAddress, NodeId(..), NodeView, PlaybackOptions, SceneName(..), Speed(..), StepCue, StepName(..), Theme, TokenLineCue, auto, backward, blueprint, dark, forward, light, stepCues, tokenLineCues, withoutBounce)
import Prim.Row (class Union)
import React.Basic.Hooks (Hook, unsafeHook)
import Unsafe.Coerce (unsafeCoerce)

foreign import data UseMarkgraf :: Type -> Type

-- | Mounts a player for the film; a different film tears it down and mounts a new one.
useMarkgraf :: forall given rest. Union given rest MarkgrafOptions => Film -> { | given } -> Hook UseMarkgraf Markgraf
useMarkgraf film options = unsafeHook (runEffectFn2 useMarkgrafImpl film (unsafeCoerce options) <#> Player.controls)

foreign import useMarkgrafImpl :: EffectFn2 Film { | MarkgrafOptions } Player.MarkgrafImpl

