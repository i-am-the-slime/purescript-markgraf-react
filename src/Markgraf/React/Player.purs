-- | A mounted player as PureScript sees it, made from what the JavaScript hook returns.
module Markgraf.React.Player
  ( Markgraf
  , Playback
  , MarkgrafImpl
  , RawCue
  , controls
  ) where

import Prelude

import Data.Maybe (Maybe)
import Data.Nullable (Nullable, toMaybe)
import Data.Time.Duration (Seconds)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, mkEffectFn1, runEffectFn1, runEffectFn2)
import Markgraf.React.Types (ClientPoint, CompleteEvent, Cue(..), CueId, Line, NodeAddress, PlaybackOptions, SceneName, Speed, StepCue, StepName)
import Prim.Row (class Union)
import React.Basic (JSX, Ref)
import Unsafe.Coerce (unsafeCoerce)
import Web.HTML.HTMLCanvasElement (HTMLCanvasElement)

-- | A mounted player. `time`, `keyframe` and `playing` change on every frame; the controls
-- | always address the player that is mounted now.
type Markgraf =
  { -- | Goes on the `<canvas>` the film is drawn into.
    elementRef :: Ref (Nullable HTMLCanvasElement)
  -- | Goes beside the canvas, both in one `position: relative` wrapper; it holds the node views.
  , viewLayer :: JSX
  , time :: Seconds
  -- | The scene being drawn; empty until the player is ready.
  , keyframe :: SceneName
  , playing :: Boolean
  -- | Zero until the player is ready.
  , duration :: Seconds
  , ready :: Boolean
  , cues :: Array Cue
  , steps :: Array StepCue
  , play :: Effect Unit
  , playWith :: Playback
  , pause :: Effect Unit
  , toggle :: Effect Unit
  -- | Clamped to the film; ends a bounded move but keeps playing or pausing.
  , seek :: Seconds -> Effect Unit
  , seekCue :: CueId -> Effect Unit
  , seekStep :: StepName -> Effect Unit
  , playToCue :: CueId -> Playback
  , playToStep :: StepName -> Playback
  , playNext :: Playback
  , playPrevious :: Playback
  -- | Plays what these source lines make again and again, until a seek or move.
  , loopLines :: { line :: Line, endLine :: Line } -> Effect Unit
  , endLoop :: Effect Unit
  , setSpeed :: Speed -> Effect Unit
  -- | Each returns the effect that stops listening.
  , onCueEnter :: (Cue -> Effect Unit) -> Effect (Effect Unit)
  , onStepEnter :: StepName -> (StepCue -> Effect Unit) -> Effect (Effect Unit)
  , onComplete :: (CompleteEvent -> Effect Unit) -> Effect (Effect Unit)
  -- | The box drawn under a point of the page, if any.
  , nodeAt :: ClientPoint -> Effect (Maybe NodeAddress)
  }

-- | A move of the playhead, with any of the playback options.
type Playback = forall given rest. Union given rest PlaybackOptions => { | given } -> Effect Unit

-- | The player as the JavaScript hook returns it, its methods uncurried.
type MarkgrafImpl =
  { elementRef :: Ref (Nullable HTMLCanvasElement)
  , viewLayer :: JSX
  , time :: Seconds
  , keyframe :: SceneName
  , playing :: Boolean
  , duration :: Seconds
  , ready :: Boolean
  , cues :: Array RawCue
  , steps :: Array StepCue
  , play :: Effect Unit
  , playWith :: EffectFn1 { | PlaybackOptions } Unit
  , pause :: Effect Unit
  , toggle :: Effect Unit
  , seek :: EffectFn1 Seconds Unit
  , seekCue :: EffectFn1 CueId Unit
  , seekStep :: EffectFn1 StepName Unit
  , playToCue :: EffectFn2 CueId { | PlaybackOptions } Unit
  , playToStep :: EffectFn2 StepName { | PlaybackOptions } Unit
  , playNext :: EffectFn1 { | PlaybackOptions } Unit
  , playPrevious :: EffectFn1 { | PlaybackOptions } Unit
  , loopLines :: EffectFn2 Line Line Unit
  , endLoop :: Effect Unit
  , setSpeed :: EffectFn1 Speed Unit
  , onCueEnter :: EffectFn1 (EffectFn1 RawCue Unit) (Effect Unit)
  , onStepEnter :: EffectFn2 StepName (EffectFn1 StepCue Unit) (Effect Unit)
  , onComplete :: EffectFn1 (EffectFn1 CompleteEvent Unit) (Effect Unit)
  , nodeAt :: EffectFn2 Number Number (Nullable NodeAddress)
  }

-- | A step or token-line cue, told apart by its `kind`.
foreign import data RawCue :: Type

-- | The player's methods, curried, and its cues told apart.
controls :: MarkgrafImpl -> Markgraf
controls impl =
  { elementRef: impl.elementRef
  , viewLayer: impl.viewLayer
  , time: impl.time
  , keyframe: impl.keyframe
  , playing: impl.playing
  , duration: impl.duration
  , ready: impl.ready
  , cues: impl.cues <#> cueOf
  , steps: impl.steps
  , play: impl.play
  , playWith: \options -> runEffectFn1 impl.playWith (allOf options)
  , pause: impl.pause
  , toggle: impl.toggle
  , seek: runEffectFn1 impl.seek
  , seekCue: runEffectFn1 impl.seekCue
  , seekStep: runEffectFn1 impl.seekStep
  , playToCue: \cue options -> runEffectFn2 impl.playToCue cue (allOf options)
  , playToStep: \step options -> runEffectFn2 impl.playToStep step (allOf options)
  , playNext: \options -> runEffectFn1 impl.playNext (allOf options)
  , playPrevious: \options -> runEffectFn1 impl.playPrevious (allOf options)
  , loopLines: \{ line, endLine } -> runEffectFn2 impl.loopLines line endLine
  , endLoop: impl.endLoop
  , setSpeed: runEffectFn1 impl.setSpeed
  , onCueEnter: \entered -> runEffectFn1 impl.onCueEnter (mkEffectFn1 (entered <<< cueOf))
  , onStepEnter: \step entered -> runEffectFn2 impl.onStepEnter step (mkEffectFn1 entered)
  , onComplete: \completed -> runEffectFn1 impl.onComplete (mkEffectFn1 completed)
  , nodeAt: \{ clientX, clientY } -> runEffectFn2 impl.nodeAt clientX clientY <#> toMaybe
  }
  where
  -- The player reads only the options that are there.
  allOf :: forall given rest. Union given rest PlaybackOptions => { | given } -> { | PlaybackOptions }
  allOf = unsafeCoerce

cueOf :: RawCue -> Cue
cueOf raw = case kindOf raw of
  "step" -> Step (unsafeCoerce raw)
  _ -> TokenLine (unsafeCoerce raw)
  where
  kindOf cue = (unsafeCoerce cue :: { kind :: String }).kind
