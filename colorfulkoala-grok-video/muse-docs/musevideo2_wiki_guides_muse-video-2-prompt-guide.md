# Muse Video 2 Prompt Guide: Tags, Timing and Exact Text
Write Muse Video 2 prompts that follow the shot: @Image and @Audio tags, positive wording, quoted on-screen text, clip length and sound notes.
Meta published a full prompting skill file alongside Muse Video 2, and most of it reads like advice from a director rather than a list of magic words. Describe what the audience sees and hears. Give every reference a job. Keep each clip to one clear action. This guide distills those rules with examples you can reuse. For field-level API settings, see the Muse Video 2 parameters reference → .
The lush summer ending state of the same walled garden with raised vegetable beds and a pear tree
The closing frame of Meta's garden time-lapse pair, a case where keyframes pin the start and end states. Source: Meta AI Research blog.
Five worked Muse Video 2 prompt examples with timings: a product spot, a UGC clip, a claymation storyboard, a first-and-last-frame garden and a noir intro.
## Name every reference and say what it is for
The prompt does not guess why you attached an image. It needs the role in words: "the courier from @Image1", "the camera move of @Video1", "the voice of @Audio1". Tags count from one within each media type, in the order the media appears in the request, and they are case sensitive. If you attach two images, they are @Image1 and @Image2 ; a third image that is not attached cannot be referenced.
Meta's skill file suggests a short "References" line at the top of a complex prompt. That is easier to audit than burying the roles in prose. A useful pattern is:
- @Image1 : main character, face and outfit source.
- @Image2 : location plate for the kitchen.
- @Audio1 : the voice of the main character.
- "the previous video": the clip being continued.
Tags name only media in the request. Continuing a clip is different: call it "the previous video" in the prompt, because @Video1 refers only to clips in reference_videos .
After the visuals, add one sentence for ambience, effects, speech and the music rule. That keeps the picture description focused and makes the audio easy to audit.
## Describe what is on screen and audible, nothing else
The model renders production notes. If the prompt says "add a title card later" or "trim the first second", those words can become an object or an action in the video. Write only what should appear and be heard in the finished clip. Remove editing instructions from the prompt and do them in your editor.
Positive phrasing also works better than negative lists. Instead of "not in her scrubs", write "in a blue suit". Naming an unwanted item can make it show up. Keep a negative only when it is a genuine constraint such as "no music" or "no speech", and even then check the result, because the skill file warns that "no music" is sometimes ignored.
## Write the exact words for on-screen text
The model can render readable text from a text-only prompt or from a reference image, but the words must be written out and quoted. A request for "a menu" or "a page of chemistry notes" leaves the wording open and the model fills it with smudges. Quote every heading, price and label, and say which surface carries each block.
A sign prompt might read: The chalkboard reads exactly "TODAY'S SPECIAL: TOMATO SOUP $8". The lettering is on the board before the shot and stays unchanged as the camera tilts down and back up. Check the spelling in the result, and keep the lettering large enough to read at 720p. If text still drifts, use a reference image with verified lettering or overlay it in post.
Official source: Video Generation Prompting: Best Practices ↗
## Pick a clip length that matches the beat count
About 10 seconds is the sweet spot for quality and prompt adherence. Longer clips are valid up to 30 seconds. They work fine for one continuous action with few beats, but a detailed script tends to lose shots, add cuts or reorder events as the clip stretches. For a scene with many beats, split it into roughly 10 second clips. That also makes a bad section cheaper to regenerate.
Meta's skill file gives a simple length table. Up to about 12 seconds, generate in one take. Between 13 and 29 seconds without dialogue, one take is still fine. With dialogue, generate the full length and repair the second half if needed. At 30 seconds, do the same. Above 30 seconds, open with a 20 to 30 second take and add 8 to 10 second extensions.
## Put spoken lines in quotes, once each
Dialogue goes in quotation marks with the speaker named. Each line should appear exactly once in the prompt. The model can add speech even when no dialogue is written, so add "no speech" when the scene should be silent. To assign a voice, bind it to the speaker and the line together: "Maya from @Image1 speaks with the voice of @Audio1 and says, 'Welcome back.'"
Lip sync and voice matching have their own rules around sample length and speaker count. The dialogue and lip sync guide → covers those in detail.
## Keep your own wording when prompting for someone else
One of the less obvious notes in Meta's guide: when you write a prompt on behalf of another person, keep their wording as written. Heavy rewriting tends to make results worse. If a client gives you a script, preserve its sentences, then add only the technical anchors the model needs: who speaks, where the camera is and what the scene sounds like.
## Build shots around one action
Fast action scenes benefit from short shots. Objects can vanish from hands between beats, and damage can reset after a cut. Name every prop a character holds, restate what has changed at the start of each shot, and split fights or chases into shorter pieces. Slow camera moves fare better than a "static camera" on a fast sprint, and big motion can cost fine detail.
For dialogue, set a realistic pace. Twenty-four words in three seconds is not going to lip-sync cleanly. Give each line its own window and leave space for the reaction. The skill file suggests marking timestamps when several speakers or shots share one clip.
## Use callouts that match the job
Meta's tool is selective about when to add constraints. "No speech" helps when characters talk unprompted. "One continuous shot, no cuts" helps on a long take that might jump cut. "No music" helps, but if music still appears, replace the audio track in post. Do not fill every prompt with restrictions you do not need; each extra constraint competes for attention.
The same logic applies to preservation phrases in edits. "Preserve 100 percent, only change the jacket" can return an unchanged copy. State the change plainly, and if the edit is read as a continuation, add "restyle @Video1, do not continue it". Our video editing guide → has templates for restyling, object swaps and camera changes.
## Reference sheets beat paragraphs of description
For a recurring character, a multi-angle sheet is stronger than a long physical description. The model draws from the images, and images outweigh contradictory text. Keep every view of the same character consistent before uploading; a conflicting keyframe can override the sheet. The reference images guide → explains which views to include for faces, props, locations and crowds.
## A reusable prompt skeleton
Part
What to write
Example
Shot
One action with a start and end
A cyclist stops at a bakery window
Subject
Name and reference role
The rider from @Image1
Setting
Place and time
A wet city street at blue hour
Light and style
Look and lens feel
Soft practical light, 35mm film grain
Camera
Position and movement
Low tracking shot, one continuous take
Sound
Ambient, effects, speech, music rule
Rain on pavement, bells, no music
Text
Exact words if any are visible
The window sign reads "OPEN DAILY"
Keep the whole thing under a few short paragraphs unless the scene needs more. Long prompts are not rewarded for length, and every extra sentence adds a requirement the model has to satisfy.
## Checking a prompt before you spend
Read the prompt back and ask four questions. Is every tag present in the request? Is a production note accidentally written as action? Are the spoken lines in quotes and said once? Does the duration give each beat enough time? Fixing those four items before generating saves far more credits than rerolling.
## FAQ
Should I use negative prompts? Write what you want to see. Use negatives only for real constraints such as no speech or no music, and verify they were honored.
Do I have to write dialogue for characters to speak? No, and that is why silent scenes need "no speech".
How long should a prompt be? Long enough to cover shot, subject, place, light, camera and sound. Most 8 to 10 second shots work best as a few tight paragraphs.
Can I include timestamps? Yes. Timed beats help multi-shot or multi-speaker clips, though times are guidance rather than frame-exact control.
Do reference tags work in the Muse app? The app uses tagged attachments the same way. The exact label style depends on the interface.
## Sources and further reading
- Video Generation Prompting: Best Practices ↗
- Video generation with Muse Video 2 ↗
- Introducing Muse Video 2 and Muse Image 2 ↗
### Next Guides
finished prompts for ads, UGC, claymation and film intros.
build sheets and keyframes that hold.
make the camera do what the prompt says.