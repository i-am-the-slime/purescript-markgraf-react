-- | The words a Markgraf player speaks: films, steps, scenes, boxes, cues and how to move
-- | between them.
module Markgraf.React.Types
  ( Film(..)
  , StepName(..)
  , SceneName(..)
  , NodeId(..)
  , CueId(..)
  , Line(..)
  , Speed(..)
  , Bounce(..)
  , Color(..)
  , Theme
  , light
  , dark
  , blueprint
  , Direction
  , auto
  , forward
  , backward
  , CueKind
  , stepCues
  , tokenLineCues
  , Easing
  , withoutBounce
  , Arrival
  , Font
  , NodeView
  , NodeAddress
  , ClientPoint
  , Cue(..)
  , StepCue
  , TokenLineCue
  , CompleteEvent
  , MarkgrafOptions
  , PlaybackOptions
  ) where

import Prelude

import Data.Newtype (class Newtype)
import Data.Time.Duration (Seconds)
import Foreign.Object (Object)
import React.Basic (JSX)

-- | A film's source, in the Markgraf language.
newtype Film = Film String

derive instance Newtype Film _
derive newtype instance Eq Film
derive newtype instance Show Film

-- | A `step "…"` of a film.
newtype StepName = StepName String

derive instance Newtype StepName _
derive newtype instance Eq StepName
derive newtype instance Ord StepName
derive newtype instance Show StepName

-- | The scene span being drawn; untitled ones are called `kf-0`, `kf-1`, …
newtype SceneName = SceneName String

derive instance Newtype SceneName _
derive newtype instance Eq SceneName
derive newtype instance Show SceneName

-- | A box of the diagram, by its id in the film.
newtype NodeId = NodeId String

derive instance Newtype NodeId _
derive newtype instance Eq NodeId
derive newtype instance Ord NodeId
derive newtype instance Show NodeId

newtype CueId = CueId String

derive instance Newtype CueId _
derive newtype instance Eq CueId
derive newtype instance Ord CueId
derive newtype instance Show CueId

-- | A source line, counted from 1.
newtype Line = Line Int

derive instance Newtype Line _
derive newtype instance Eq Line
derive newtype instance Ord Line
derive newtype instance Show Line

-- | `Speed 1.0` is normal.
newtype Speed = Speed Number

derive instance Newtype Speed _
derive newtype instance Eq Speed
derive newtype instance Show Speed

-- | How much an arriving box bounces, from 0 to 1.
newtype Bounce = Bounce Number

derive instance Newtype Bounce _
derive newtype instance Eq Bounce
derive newtype instance Show Bounce

-- | `#hex` or `oklch(l c h)`.
newtype Color = Color String

derive instance Newtype Color _
derive newtype instance Eq Color
derive newtype instance Show Color

newtype Theme = Theme String

derive newtype instance Eq Theme
derive newtype instance Show Theme

light :: Theme
light = Theme "light"

dark :: Theme
dark = Theme "dark"

blueprint :: Theme
blueprint = Theme "blueprint"

newtype Direction = Direction String

derive newtype instance Eq Direction
derive newtype instance Show Direction

auto :: Direction
auto = Direction "auto"

forward :: Direction
forward = Direction "forward"

backward :: Direction
backward = Direction "backward"

-- | The cues a move may stop at.
newtype CueKind = CueKind String

derive newtype instance Eq CueKind
derive newtype instance Show CueKind

stepCues :: CueKind
stepCues = CueKind "step"

tokenLineCues :: CueKind
tokenLineCues = CueKind "tokenLine"

-- | Markgraf's playhead easing is a spring that never overshoots; this is the only one.
newtype Easing = Easing { bounce :: Int }

withoutBounce :: Easing
withoutBounce = Easing { bounce: 0 }

-- | A pulse on one box when a move arrives; `path` holds its enclosing boxes, outermost first.
type Arrival = { node :: NodeId, path :: Array NodeId, bounce :: Bounce }

-- | A browser-loadable upright font; `weight` is a CSS font-weight descriptor like `"400 700"`.
type Font = { family :: String, url :: String, weight :: String }

-- | Live React content on the front face of one box.
type NodeView = { node :: NodeId, path :: Array NodeId, content :: JSX }

-- | A box with its enclosing boxes, outermost first.
type NodeAddress = { node :: NodeId, path :: Array NodeId }

-- | A point on the page as a mouse event gives it.
type ClientPoint = { clientX :: Number, clientY :: Number }

data Cue
  = Step StepCue
  | TokenLine TokenLineCue

type StepCue =
  { id :: CueId
  , index :: Int
  , time :: Seconds
  , endTime :: Seconds
  , path :: Array NodeId
  , name :: StepName
  }

type TokenLineCue =
  { id :: CueId
  , index :: Int
  , time :: Seconds
  , endTime :: Seconds
  , path :: Array NodeId
  , tokenIndex :: Int
  , lineIndex :: Int
  , text :: String
  , from :: NodeId
  , to :: NodeId
  }

-- | Where a move ended, and whether it got there.
type CompleteEvent =
  { reason :: String
  , direction :: Direction
  , targetId :: CueId
  , targetStep :: StepName
  , reached :: Boolean
  , time :: Seconds
  }

-- | Everything `useMarkgraf` takes; pass any of it.
type MarkgrafOptions =
  ( theme :: Theme
  -- | Defaults to true: the canvas around the film stays see-through.
  , transparent :: Boolean
  -- | Tints the box under the pointer.
  , hover :: Boolean
  -- | Holds the film on its frame while true.
  , paused :: Boolean
  , nodeViews :: Array NodeView
  , font :: Font
  -- | Colours for roles, like `accent` for the travelling dot.
  , colors :: Object Color
  )

-- | How the playhead moves; pass any of it.
type PlaybackOptions =
  ( direction :: Direction
  , speed :: Speed
  -- | How long a bounded move takes; with easing or arrival it wins over speed.
  , duration :: Seconds
  , loop :: Boolean
  , stopAt :: Array CueKind
  , easing :: Easing
  , arrival :: Arrival
  )
