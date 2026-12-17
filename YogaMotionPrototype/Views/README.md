# YogaMotionPrototype — Final Pexels Version

This project starts from the previous COMPLETE working version.

UNCHANGED:
- Full-screen home animation
- Floating/depth motion paths
- Tiny -> grow -> move outward -> leave-screen behavior
- Top controls
- Bottom category bar
- Detail UI
- Detail autoplay
- Detail video switching
- Restart-from-zero behavior
- Existing transitions and timing

ONLY CHANGED:
- Local `video1`, `video2`, ... resources were replaced by dynamic Pexels video URLs.

## Required setup

Open `PexelsAPIClient.swift` and replace:

    PASTE_VALID_PEXELS_API_KEY_HERE

with a CURRENT VALID Pexels API key.

The previously tested key returned HTTP 401 ("Invalid API key"), so do not use that rejected key.

## Important

Remote videos can buffer on first load. That is network behavior, not a change to the animation.

The home still uses the same number of animated motion lanes. The API fetches 20 videos and those practices feed the same existing animation/filter/detail flow.
