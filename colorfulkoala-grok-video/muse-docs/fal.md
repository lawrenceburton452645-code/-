Meta Muse Video 2 generates up to 30 seconds of 720p video with native dialogue and sound. For realism, write five blocks in order: a genre line (candid documentary, found footage or feature film), a look-and-texture paragraph that asks for imperfection, sound and dialogue rules (each line said once, no music), five timestamped beats with one quoted line each, and an ending line that leaves the scene open and bans captions and logos. On fal it costs $0.04 per second, or $1.20 for a 30-second clip.
Meta Muse Video 2 generates up to 30 seconds of 720p video with synchronized dialogue and sound in a single call. That is long enough for a full conversation, which is exactly where most AI video falls apart: actors who pose, lines that repeat, music nobody asked for, and a camera that knows what is about to happen.
This guide breaks down seven prompts that avoid all of that. Each one produced a single 30-second clip with no editing. Five read as candid UGC or found footage, two as feature-film scenes, and each one teaches one technique you can reuse.
The seven prompts and example clips in this guide were created by gokaygokay , Creative Engineer at fal, and first shared on X .
### fal MODEL APIs
The fastest, cheapest and most reliable way to run genAI models. 1 API, 100s of models
### fal SERVERLESS
Scale custom models and apps to thousands of GPUs instantly
### fal COMPUTE
A fully controlled GPU cloud for enterprise AI training + research
## What is Meta Muse Video 2?
Muse Video 2 is Meta's video model with native audio: it generates picture, dialogue, lip sync and location sound together. On fal it is available as five endpoints that share the same prompting style.
Endpoint
What it does
meta/muse-video-2/text-to-video
Video with audio from a text prompt
meta/muse-video-2/image-to-video
Animates an image used as the first frame
meta/muse-video-2/reference-to-video
Uses up to 20 reference images (characters, products, places) and up to 5 voice or music clips
meta/muse-video-2/video-to-video
Restyles or edits an existing video with text instructions
meta/muse-video-2/continue-video
Continues a video from its final frame
Spec
Value
Duration
4 to 30 seconds (default 5)
Resolution
720p
Aspect ratios
16:9, 9:16, 1:1, 4:3, 3:4, 21:9
Prompt length
Up to 10,000 characters
Audio
Native: dialogue, lip sync, ambient sound
Price on fal
$0.04 per second ($1.20 for 30 s)
All seven prompts below use text-to-video at the full 30 seconds. The candid clips use 16:9 and the film scenes use 21:9.
## The five-block structure behind every prompt
Every prompt in this guide follows the same order. Once you see it, you can write your own in a few minutes.
Block
What it does
Example
1. Genre line
Tells the model what kind of footage this is and who is in it
"Found footage of a wonderfully specific, unscripted moment, already unfolding as the clip starts."
2. Look and texture
Colour, light, skin, clothing, and how the camera behaves
"Real skin, sweat, slightly wonky teeth, clothing lived in."
3. Sound and dialogue rules
Location sound, number of voices, lip sync, how lines are delivered
"Say each quoted line just ONCE in its allotted interval, in order."
4. Timestamped beats
Five beats across 30 s, each with action plus one quoted line
6-11s: Tech replies close to the camera, "It's sat down, actually..."
5. Ending line
How the clip ends, plus what must not appear
"No captions, graphics, logos or recording interface."
Blocks 1 to 3 are mostly reusable boilerplate. Blocks 4 and 5 are where each scene becomes specific.
### Three realism templates
The seven prompts use three "registers". Copy the boilerplate for the register you want and change only the specifics.
Candid documentary (best for UGC and interviews). Used in prompts 1 and 3.
An unguarded thirty seconds of real life. Candid observational footage with the specificity and immediacy of a superb fly-on-the-wall documentary. [Who, where, what they're doing.] [Camera: handheld home video / honest handheld local footage, plus one small imperfection.] [Language and accent.]

[Three specific colours or materials in the scene.] Honest unretouched faces, flyaway hair, fabric with wear. Leave the background alive. Framing responds to people a fraction late. No poses or theatrical acting.

Live sound: [three or four specific location sounds]. Intelligible English dialogue, two distinct natural voices, accurate lip sync, no soundtrack or narration. The quoted lines happen once each, in order, casually, as if just thought of. Keep the hesitation and breaths. Let one reply start on the tail of a laugh or a sentence.

[Five timestamped beats.]

They carry on with what they are doing as recording stops. Natural motion, ordinary exposure, no slow motion, titles, subtitles, logos or camera interface.
Found footage (best for "caught on camera" moments and selfie UGC). Used in prompts 2 and 7.
Found footage of a wonderfully specific, unscripted moment, already unfolding as the clip starts. [Who, where, why the camera is recording.] [Camera position.] [Language and accent.]

[Light and three specific colours or materials.] Real skin, sweat, slightly wonky teeth, clothing lived in. Ordinary available light. People keep doing their task while speaking. Stay interested in whoever is listening. Capture involuntary micro expressions and tiny shifts of attention, without a staged reaction or any posing. One unbroken real-time shot at normal speed. Camera lags a little behind the action.

Live synchronous location sound: [three specific sounds]. Two natural distinct English voices. Intimate detail, perfectly intelligible, accurate lip sync. Start talking immediately. Say each quoted line just ONCE in its allotted interval, in order. Let a breath catch or a reply run into the previous line. Uneven pace. No voiceover, no music.

[Five timestamped beats.]

The conversation spills beyond the recording. Leave any spare time to location noise, moving hands and glances, no repeated dialogue. No captions, graphics, logos or recording interface.
Feature film (best for cinematic dialogue scenes). Used in prompts 4, 5 and 6.
A 30-second scene from a beautifully photographed live-action feature film. [Genre.] Hyperreal, tactile production design, natural skin and expressive eyes, physically real motion, 24 fps. Color palette: [three colours].

[Time, place, characters with age, look and wardrobe.] [Light and camera style.] [Tone of the exchange.]

Start the conversation immediately. Clear, close, continuous English dialogue, distinct voices, natural quick exchanges. Speak all quoted lines in order, with precise lip sync. Same actors, wardrobe, voices and location across five distinct camera setups. Cut on reactions. Subtle background sound below the dialogue: [three or four sounds].

[Five timestamped beats, each opening with a camera setup: "Cut to a long lens close-up on..."]

Let the last reaction land. Fill the screen with the film image. No subtitles, captions, text, logos or narration.
## The seven prompts
Each prompt is shown in full, exactly as it was run. The heading names the one technique it demonstrates.
### 1. The rugby interview: let the answer arrive in two parts
An unguarded thirty seconds of real life. Candid observational footage with the specificity and immediacy of a superb fly-on-the-wall documentary. A field-side volunteer in suburban Melbourne is trying to record a short interview after an amateur rugby game. Mikey, 28, Tongan Australian, grass stuck to his wet hair, red training bib, drinking out of a squeeze bottle. The female interviewer is off camera. Honest handheld local sports footage, one slightly misjudged zoom in. Australian English.

Pale sky reflected in dark eyes, cheap leaf green plastic fencing and a scarlet sports bib. Honest unretouched faces, flyaway hair, fabric with wear. Leave the background alive. Framing responds to people a fraction late. No poses or theatrical acting.

Live sound: distant whistles, ball bouncing out of frame, a zipper and light wind. Intelligible English dialogue, two distinct natural voices, accurate lip sync, no soundtrack or narration. The quoted lines happen once each, in order, casually, as if just thought of. Keep the hesitation and breaths. Let one reply start on the tail of a laugh or a sentence.

0-7s: He is still swallowing when the woman asks "So, how's the shoulder? We heard you were out for another six weeks at least."

7-11s: Mikey looks down at his own shoulder. Mikey says "Uh, pretty good. Hang on. Who do you reckon I am?"

11-18s: The interviewer says "You're Nick. You're... oh, don't tell me. Please don't tell me I've done this again."

18-24s: Mikey tries very hard to stay serious. Mikey says "Nick's my brother. That's him over there with his arm in a sling."

24-30s: She starts laughing. The woman asks "How far into that were you gonna let me get?" Mikey grins sideways at a teammate and puts the bottle back to his lips.

They carry on with what they are doing as recording stops. Natural motion, ordinary exposure, no slow motion, titles, subtitles, logos or camera interface.
Why it works
- The answer comes in two parts. "Uh, pretty good. Hang on." is the polite reflex, then the real reply follows. Real people answer like that; scripted characters don't.
- The first beat starts mid-action. "He is still swallowing when..." means the subject is not ready for the camera, which kills the posed look.
- An off-camera voice makes the camera a participant, which is the core of the interview UGC format.
- One deliberate camera mistake ("one slightly misjudged zoom in") reads as a human operator.
### 2. The reporter and the pigeon: let the camera be late
Found footage of a wonderfully specific, unscripted moment, already unfolding as the clip starts. Local news camera unintentionally still recording in Bristol before a live cross. Sturdy middle-aged female reporter Pip wearing a wired earpiece, alone at a bus stop. Friendly young male sound tech off camera. Locked long lens. West Country English.

Hard low sun across orange safety barriers, windblown taupe blazer. Real skin, sweat, slightly wonky teeth, clothing lived in. Ordinary available light. People keep doing their task while speaking. Stay interested in whoever is listening. Capture involuntary micro expressions and tiny shifts of attention, without a staged reaction or any posing. One unbroken real-time shot at normal speed. Camera lags a little behind the action.

Live synchronous location sound: city buses braking, hiss of pneumatic doors, tie mic crackle. Two natural distinct English voices. Intimate detail, perfectly intelligible, accurate lip sync. Start talking immediately. Say each quoted line just ONCE in its allotted interval, in order. Let a breath catch or a reply run into the previous line. Uneven pace. No voiceover, no music.

0-6s: Pip half whispers, "Has that pigeon gone? Please don't pan over to it. I can feel it there."

6-11s: Tech replies close to the camera, "It's sat down, actually. It's got its feet tucked in and everything."

11-17s: Pip maintains a presenter's neutral smile. "Could you just walk towards me quite slowly, like you need to fix something?"

17-22s: He asks, "Is this the one you were feeding bits of your sandwich earlier?"

22-30s: Pip's gaze drops. "Yeah, well, it was on the pavement then. It's on my shoe now." Camera tilts down, belatedly.

The conversation spills beyond the recording. Leave any spare time to location noise, moving hands and glances, no repeated dialogue. No captions, graphics, logos or recording interface.
Why it works
- "Camera tilts down, belatedly." The camera reacts after the line, not before it. A camera that anticipates the action is one of the clearest signs of AI video.
- A reason the camera is rolling ("unintentionally still recording... before a live cross") justifies the locked framing and the unguarded talk.
- Tension between face and words. Pip "maintains a presenter's neutral smile" while asking for help, which gives the model a micro-expression to play.
- Sound tied to the setting: bus brakes, pneumatic doors and tie-mic crackle place the clip in a real street.
### 3. The rooftop guitar: give both people the same problem
An unguarded thirty seconds of real life. Candid observational footage with the specificity and immediacy of a superb fly-on-the-wall documentary. A small roof terrace in Athens after a family dinner. A niece films her Greek uncle Theo, 62, silver curls, white short sleeve shirt and battered acoustic guitar, searching for a chord. His adult daughter Eleni in faded denim sits on the wall beside him shelling pistachios. Intimate English with light Greek accents. Handheld home video. Nothing staged. One lazy sideways reframe.

Warm last sunlight on raw concrete, distant hills turning mauve, white cotton shirts moving in a soft wind. Honest unretouched faces, flyaway hair, fabric with wear. Leave the background alive. Framing responds to people a fraction late. No poses or theatrical acting.

Live sound: unamplified old acoustic guitar string squeaks, a passing motorbike, pigeons and distant pots in a kitchen. Intelligible English dialogue, two distinct natural voices, accurate lip sync, no soundtrack or narration. The quoted lines happen once each, in order, casually, as if just thought of. Keep the hesitation and breaths. Let one reply start on the tail of a laugh or a sentence.

0-6s: Start on his fingers picking the same three notes. Theo says "No, that's wrong. There was a funny little bit before the singing started."

6-14s: The phone drifts up to Eleni. Eleni says "I know the bit. Give it here a second. No, actually, leave your hand there."

14-19s: Theo keeps his fingers still, looking at her. Theo asks "This one? Where your thumb is? I haven't done this in years."

19-26s: Eleni leans close and says "Move that one down. There. Play it now, slowly. From where you were before."

26-30s: He picks the phrase correctly. Theo breathes "Oh, there she is." He glances up, delighted, and Eleni joins in humming the next few notes. End while he is still playing.

They carry on with what they are doing as recording stops. Natural motion, ordinary exposure, no slow motion, titles, subtitles, logos or camera interface.
Why it works
- A shared, physical problem (finding a chord) gives both people something to do with their hands, so nobody stands and delivers lines.
- A third person holds the camera. "A niece films" explains the handheld movement and where the camera drifts ("The phone drifts up to Eleni").
- Self-correction in the dialogue. "Give it here a second. No, actually, leave your hand there." Changing your mind mid-sentence is very human.
- It ends mid-action: "End while he is still playing."
### 4. The Western: give a squint a reason
A 30-second scene from a beautifully photographed live-action feature film. Desert western. Hyperreal, tactile production design, natural skin and expressive eyes, physically real motion, 24 fps. Color palette: Burnt sienna, bone, sage.

High noon in the Utah badlands, 1890. A black mare at a weathered hitching rail between Rose, a stern older Mexican American rancher in a flat black hat, and Will, a dusty young cowboy in sun bleached linen. Harsh overhead light, polarized sky, long horizontal compositions, laconic deadpan bargaining.

Start the conversation immediately. Clear, close, continuous English dialogue, distinct voices, natural quick exchanges. Speak all quoted lines in order, with precise lip sync. Same actors, wardrobe, voices and location across five distinct camera setups. Cut on reactions. Subtle background sound below the dialogue: dry cicadas, leather creak, horse breathing, a single slide guitar.

0-6s: Low wide angle between the mare's legs, Will lifts his hat. Will says "I'll give you forty for the horse and another five for the saddle."

6-13s: Cut to a long lens close-up on Rose in hat shadow. Rose says "That horse found water in August. What exactly can you do for forty dollars?"

13-18s: Cut to Will framed under the mare's neck. Will says "I can mend a fence. I cook alright. I don't talk much."

18-24s: Cut to Rose squinting, amused. Rose says "You been talking since you got here. How are you with a shovel?"

24-30s: Cut far wide. Rose walks the mare toward a line of fence posts. Will calls "Is this a job interview?" Rose calls back "Started about ten dollars ago."

Let the last reaction land. Fill the screen with the film image. No subtitles, captions, text, logos or narration.
Why it works
- The squint has a motive. "Rose squinting, amused" follows a line that gives her something to be amused by. An expression with a reason reads as acting; an expression without one reads as a filter.
- Five named camera setups, one per beat, each opening with "Cut to...". This is how you get a cut scene from a single generation.
- A continuity line: "Same actors, wardrobe, voices and location across five distinct camera setups" keeps the cuts from drifting.
- A three-colour palette ("Burnt sienna, bone, sage") does more for the grade than a paragraph of adjectives.
### 5. The rally crash: save three seconds for the person listening
An emotionally devastating, extremely realistic live-action motorsport reckoning scene, 30 seconds from a meticulously shot widescreen motion picture. On a remote Moroccan rally stage after a crash, an overturned white rally car in the distance. The two unharmed drivers sit against a boulder in torn unbranded racing suits, helmets off. Amina, Moroccan woman driver of 36 with a long braid, and Gus, her wiry older Australian navigator in orange. Dust caked into the creases of their faces. Abrasive sun and brutal handheld immediacy.

Color and light: Blistering orange dust, graphite skin of a wrecked rally car, hard azure afternoon. 35mm grain, luminous falloff, nuanced contrast, fine pores, moist eyes with real catchlights. Restrained performances. Tiny involuntary changes in the face betray what the actors are trying to hide. No theatrical gestures. Match faces, clothing and eye lines across cuts.

Sound: engine cooling with little metallic ticks, dry crosswind, the distant churn of a helicopter, no music. Natural, intimately recorded English speech dominates the mix. Speak the exact quoted lines once each, in sequence, with distinct consistent voices, impeccable lip sync. Begin immediately.

0-6s: Begin long and low through heat shimmer, pushing toward them. Amina says "I heard you shouting. I thought you were telling me to go faster."

6-14s: Cut tight to Gus staring straight ahead. Gus says "I said left. I said it three times. You even said it back to me."

14-19s: Whip to her gritty profile. Amina says "Then why blame the notes? They're going to let you go."

19-25s: Cut down between them to a folded pace book, tilt slowly into Gus's face. Gus says "I had twenty good years. You've got your first real shot."

25-30s: Extreme close on Amina. She says "Give me the radio, Gus." He looks round. Her lips press white. One decisive shake of her head.

Keep the final three seconds wordless for the reaction, with location sound continuing. No captions, no text or logos, no narration. Full bleed widescreen.
Why it works
- "Keep the final three seconds wordless for the reaction." Without this, the model tends to fill every second with speech. Reserving silence is what lets the decision land.
- Restraint is written in: "Restrained performances. Tiny involuntary changes in the face betray what the actors are trying to hide. No theatrical gestures."
- Physical detail on faces ("dust caked into the creases", "fine pores, moist eyes with real catchlights") pushes against the smooth AI-skin look.
- "Unbranded racing suits" keeps real logos out of the frame.
### 6. The apricot orchard: let the location finish the thought
A 30-second scene from a beautifully photographed live-action feature film. Summer homecoming. Hyperreal, tactile production design, natural skin and expressive eyes, physically real motion, 24 fps. Color palette: Apricot gold, olive leaf, dusty lilac.

An old orchard in the hills of Sicily in the last long rays of August. A 65-year-old sun-weathered Italian father Paolo in a linen vest on a low wooden ladder. His adult daughter Rosa with dark curls in a lavender sundress below. Warm Italian-accented English. Sensuous backlight through leaves, soft handheld intimacy.

Start the conversation immediately. Clear, close, continuous English dialogue, distinct voices, natural quick exchanges. Speak all quoted lines in order, with precise lip sync. Same actors, wardrobe, voices and location across five distinct camera setups. Cut on reactions. Subtle background sound below the dialogue: cicadas, fruit falling softly in grass, faraway church bell.

0-7s: View from up among the apricots looking down. Rosa asks "Papa, how much did the man from the hotel offer you for this place?"

7-13s: Cut from the basket up at Paolo, fingers stained with fruit. Paolo says "Enough that I could sit in the shade the rest of my life."

13-19s: Cut lateral through hanging branches as Rosa smiles sadly. Rosa says "So why didn't you take it? You complain about your knees every morning."

19-24s: Cut to their hands as Paolo gives her a ripe apricot. Paolo says "I asked him where I was supposed to get my shade."

24-30s: Cut to their profiles under the enormous tree. Rosa asks "And?" Paolo says "He was going to put a swimming pool right here."

Let the last reaction land. Fill the screen with the film image. No subtitles, captions, text, logos or narration.
Why it works
- The place is the punchline. The final cut goes "to their profiles under the enormous tree" as Paolo explains the tree would be replaced. The location finishes the thought, so the dialogue doesn't have to.
- Camera positions inside the set ("from up among the apricots", "through hanging branches", "from the basket") give depth and foreground, not just angles.
- Sound that belongs to the place: fruit falling softly in grass and a faraway church bell.
### 7. The accidental selfie: let the speaker operate the camera
Found footage of a wonderfully specific, unscripted moment, already unfolding as the clip starts. A retired Filipina seamstress named Mila and her adult grandson Rob in Winnipeg. Slightly too-tight landscape selfie from her outstretched hand, Rob leans into the edge of frame. His chin is cut off. She is teaching herself to film.

Rainy afternoon light through lace, teal sewing machine, rose cardigan. Real skin, sweat, slightly wonky teeth, clothing lived in. Ordinary available light. People keep doing their task while speaking. Stay interested in whoever is listening. Capture involuntary micro expressions and tiny shifts of attention, without a staged reaction or any posing. One unbroken real-time shot at normal speed. Camera lags a little behind the action.

Live synchronous location sound: raspy spools turning, old clock, snip of thread. Two natural distinct English voices. Intimate detail, perfectly intelligible, accurate lip sync. Start talking immediately. Say each quoted line just ONCE in its allotted interval, in order. Let a breath catch or a reply run into the previous line. Uneven pace. No voiceover, no music.

0-6s: Mila peers at the screen. "When I tell you to smile, that's when I push the red one?"

6-12s: Rob reaches across. "No, Lola, the little square means it's going. You've been filming for a while."

12-17s: She moves it farther away. "How long is a while? Just since you came and sat down?"

17-22s: Rob stifles a laugh. "It's on twenty-three minutes. What were you doing before I got here?"

22-30s: Mila thinks and says plainly, "I had a very good scratch. How do I get rid of that?" The view tips.

The conversation spills beyond the recording. Leave any spare time to location noise, moving hands and glances, no repeated dialogue. No captions, graphics, logos or recording interface.
Why it works
- The speaker holds the camera, so her actions move the frame: "She moves it farther away", "The view tips." This is the most direct route to selfie-style UGC.
- Bad framing on purpose: "Slightly too-tight landscape selfie... His chin is cut off." Real phone footage is rarely composed well.
- The dialogue is about the recording itself, which makes the camera part of the story instead of an invisible observer.
## The realism phrase bank
These phrases recur across the seven prompts. Use them as building blocks.
Goal
Phrases that work
Kill the "AI render" look
"Honest unretouched faces, flyaway hair, fabric with wear" · "Real skin, sweat, slightly wonky teeth, clothing lived in" · "fine pores, moist eyes with real catchlights"
Make the camera human
"Framing responds to people a fraction late" · "Camera lags a little behind the action" · "one slightly misjudged zoom in" · "One lazy sideways reframe" · "Camera tilts down, belatedly"
Stop posing and over-acting
"No poses or theatrical acting" · "without a staged reaction or any posing" · "Restrained performances" · "No theatrical gestures"
Get micro-expressions
"Capture involuntary micro expressions and tiny shifts of attention" · "Tiny involuntary changes in the face betray what the actors are trying to hide"
Keep the scene alive around the speaker
"Leave the background alive" · "People keep doing their task while speaking" · "Stay interested in whoever is listening"
Natural dialogue delivery
"as if just thought of" · "Keep the hesitation and breaths" · "Let one reply start on the tail of a laugh or a sentence" · "Uneven pace"
Stop repeated lines
"Say each quoted line just ONCE in its allotted interval, in order" · "no repeated dialogue"
Stop music and narration
"no soundtrack or narration" · "No voiceover, no music"
Keep time real
"One unbroken real-time shot at normal speed" · "no slow motion"
Avoid an artificial ending
"They carry on with what they are doing as recording stops" · "The conversation spills beyond the recording" · "End while he is still playing"
Keep overlays out
"No captions, graphics, logos or recording interface" · "no... titles, subtitles, logos or camera interface"
## How to write the timestamped beats
The beats are where most of the realism comes from. The pattern across all seven prompts:
- Five beats in 30 seconds, each 4 to 8 seconds long.
- Each beat opens with an action or camera move, then one quoted line. For example: "Mikey looks down at his own shoulder. Mikey says..."
- Name the speaker on every line. With two voices, "Rose says" or "Tech replies" keeps lip sync on the right face.
- Keep lines short. The rugby prompt carries about 64 words of dialogue over 30 seconds, roughly two words per second. That leaves room for breaths, pauses and reactions.
- Give reactions their own time. Beats like "Mikey tries very hard to stay serious" or "Pip's gaze drops" are where the micro-expressions happen.
- Leave the end open, either with silence (prompt 5) or an action that continues past the cut (prompts 1, 3 and 7).
## Using these prompts for UGC ads
The candid and found-footage registers translate directly to creator-style ads. A few adjustments:
- Switch to vertical. Set aspect_ratio to 9:16 and describe the framing that goes with it: "vertical phone video held at arm's length", "front camera selfie".
- Use the selfie pattern from prompt 7. When the speaker holds the phone, every hand movement becomes a camera movement, which is the signature of real UGC.
- Put the product in someone's hands, not in front of the camera. The prompts that work best give people a task (drinking, shelling pistachios, tuning a guitar). Make using the product the task.
- Lock the product and the creator with reference-to-video. meta/muse-video-2/reference-to-video takes up to 20 images. Pass a product photo and a creator photo and refer to them as @Image1 and @Image2 in the prompt.
- Lock the voice. Reference-to-video also takes up to five voice clips ( @Audio1 and so on), so the same creator can sound the same across a series.
- Keep the negatives. "No captions, graphics, logos or recording interface" keeps the clip clean so you can add your own captions and end card in the edit.
A UGC starting point built on the found-footage template:
Found footage of a wonderfully specific, unscripted moment, already unfolding as the clip starts. Vertical front-camera phone video held at arm's length. The woman from @Image1, early 30s, in her small kitchen on a weekday morning, is filming a quick video for a friend while making coffee with the grinder from @Image2. American English.

Soft window light, chipped white mug, oat-coloured sweater. Real skin, slightly tired eyes, clothing lived in. Ordinary available light. She keeps doing her task while speaking. Capture involuntary micro expressions, without a staged reaction or any posing. One unbroken real-time shot at normal speed. Camera lags a little behind her movements.

Live synchronous sound: the grinder whirring, a spoon on ceramic, a radio faintly in another room. One natural voice, perfectly intelligible, accurate lip sync. Start talking immediately. Say each quoted line just ONCE in its allotted interval, in order. Uneven pace. No voiceover, no music.

0-5s: She tilts the phone toward the grinder. "Okay, so you asked what I use. It's this one."
5-11s: She presses it, waits, glances back at the screen. "It's loud for like three seconds and then you're done."
11-15s: She taps the grounds into the filter and shrugs. "That's it. That's the whole review."

The video spills beyond the recording. No captions, graphics, logos or recording interface.
Keep anything the creator says about the product true. The model will say whatever you write.
## Common problems and fixes
Problem
Fix
Lines repeat or loop near the end
"Say each quoted line just ONCE in its allotted interval, in order" plus "Leave any spare time to location noise... no repeated dialogue"
Music appears under the dialogue
"no soundtrack or narration" or "No voiceover, no music". For film scenes where you want a little score, name one instrument: "a single slide guitar"
People pose or look into the lens
Give them a task ("People keep doing their task while speaking") and add "No poses or theatrical acting"
Skin looks smooth and plastic
Add texture: "Honest unretouched faces", "fine pores", "dust caked into the creases of their faces"
The camera feels robotic
Add one deliberate imperfection ("one slightly misjudged zoom") and a late reaction ("Camera tilts down, belatedly")
Captions or UI appear
End with "No captions, graphics, logos or recording interface"
Characters or wardrobe drift between cuts
"Same actors, wardrobe, voices and location across five distinct camera setups" or "Match faces, clothing and eye lines across cuts"
The ending feels abrupt or staged
Reserve silence ("Keep the final three seconds wordless") or let the action continue ("They carry on... as recording stops")
## Run it on fal
Install the client and set your key:
pip install fal-client
export FAL_KEY="your-fal-key"
Then generate a 30-second clip with any of the prompts above:
import fal_client

prompt = open("rugby_interview.txt").read()  # any prompt from this guide

result = fal_client.subscribe(
    "meta/muse-video-2/text-to-video",
    arguments={
        "prompt": prompt,
        "duration": 30,
        "aspect_ratio": "16:9",   # 21:9 for the film scenes, 9:16 for vertical UGC
        "resolution": "720p",
    },
)
print(result["video"]["url"])
For product or creator consistency, switch to reference-to-video and pass the images and voice clips in the same order you name them in the prompt:
result = fal_client.subscribe(
    "meta/muse-video-2/reference-to-video",
    arguments={
        "prompt": ugc_prompt,  # refers to @Image1, @Image2, @Audio1
        "reference_image_urls": [creator_photo_url, product_photo_url],
        "reference_audio_urls": [creator_voice_url],
        "duration": 15,
        "aspect_ratio": "9:16",
    },
)
At $0.04 per second, the seven 30-second clips in this guide cost $8.40 to generate. Try Meta Muse Video 2 on fal
## Frequently asked questions
### How long can a Meta Muse Video 2 clip be?
Between 4 and 30 seconds per generation, at 720p. To go longer, use the continue-video endpoint, which extends a clip from its final frame.
### Does Muse Video 2 generate audio and dialogue?
Yes. Dialogue, lip sync and location sound are generated with the picture. Put each line in quotes, name the speaker, and describe the background sound you want.
### How much does Meta Muse Video 2 cost on fal?
$0.04 per second of output for text-to-video, image-to-video and reference-to-video. A 30-second clip costs $1.20.
### How do I stop Muse Video 2 from repeating dialogue?
Tell it how often to say each line and what to do with leftover time: "Say each quoted line just ONCE in its allotted interval, in order" and "Leave any spare time to location noise, moving hands and glances, no repeated dialogue."
### How do I make AI video look like real UGC?
Name the footage type first ("found footage", "candid observational footage"), give people a task while they talk, write in camera imperfections ("framing responds a fraction late"), and ban overlays and music. Shoot vertical (9:16) and let the speaker hold the phone, as in the selfie prompt.
### Can I keep the same person or product across clips?
Use meta/muse-video-2/reference-to-video , which accepts up to 20 reference images and up to 5 voice or music clips. Refer to them as @Image1 , @Audio1 and so on in the prompt.
### Should I write dialogue with timestamps?
Yes, for anything longer than a few seconds. All seven prompts in this guide split 30 seconds into five timestamped beats with one line each, which keeps lines in order and leaves room for reactions.
## Recently Added
### comfy-org / tatami/image-to-material
Predict PBR materials from images using Comfy's Tatami
### ace-music / v1/flash/text-to-music
Generate music with optional lyrics from text using ACE Music's V1 Flash
### alibaba / happy-oyster-1-5
Creates an interactive world from a prompt and a first-frame image. Supports real-time exploration in first or third person, live text instructions, and 480p or 720p video.
### veed / fabric-2.0
VEED Fabric 2.0 is an image-to-video API that turns any image into a talking video, up to 5 minutes long.
### ideogram / v4.6/layerize
Ideogram 4.6 Layerize separates a flat image into a background and individual object layers at 1K or 2K, with optional text guidance and positioning data for recompositing the layers.
### mirelo-ai / sfx2.1/video-to-video/mono
Adds synchronized mono sound effects to a video and returns the video with the sound mixed in.
### mirelo-ai / sfx2.1/video-to-audio/mono
Generates synchronized mono sound effects for a video as audio files, with speech preserved or separated.
### mirelo-ai / sfx2.1/text-to-audio/mono
Generates mono sound effects and ambience from a text description, up to 600 seconds long, with up to 4 variations per request.
### mirelo-ai / sfx2.1/video-to-video
Adds synchronized stereo sound effects to a video, placed left and right with what is on screen, and returns the video with the sound mixed in. Mono at /mono.
### mirelo-ai / sfx2.1/video-to-audio
Generates synchronized stereo sound effects for a video as audio files, placed left and right with what is on screen, with speech preserved or separated. Mono at /mono.
### mirelo-ai / sfx2.1/text-to-audio
Generates stereo sound effects and ambience from a text description, up to 600 seconds long, with up to 4 variations per request. Mono at /mono.
### speridlabs / iris360-dev/fast
Generates a 3200 × 1600 equirectangular 360° panorama in 8 steps from a text prompt, up to four photos of the same place, or both.
### speridlabs / iris360-dev
Generates a 3200 × 1600 equirectangular 360° panorama in 50 steps from a text prompt, up to four photos of the same place, or both.
### speridlabs / iris360-pro
Generates a 360° equirectangular panorama from a prompt, up to 10 photos of one place, or both. The first photo sets the forward view. The 8192-pixel option upscales the 4096-pixel panorama 2×.
### bytedance / seedance-2.6/flash/reference-to-video
Dreamina Seedance 2.6 Flash is the fast tier of Seedance 2.6. It generates, edits and extends video from image, video and audio references, 4 to 30 seconds at 720p or 1080p.
### bytedance / seedance-2.6/flash/image-to-video
Dreamina Seedance 2.6 Flash is the fast tier of Seedance 2.6. It animates a still image into a 4 to 30 second clip with native audio at 720p or 1080p, with optional end-frame control.
### bytedance / seedance-2.6/flash/text-to-video
Dreamina Seedance 2.6 Flash is the fast tier of Seedance 2.6. It generates 4 to 30 second video with native audio from a text prompt at 720p or 1080p.
### microsoft / mai-voice-2.1/flash/text-to-speech
MAI-Voice-2.1-Flash is Microsoft's low-latency expressive text-to-speech model for voice agents, with prebuilt voices and speaking styles across 28 locales.
### microsoft / mai-transcribe-2-streaming/speech-to-text
MAI-Transcribe-2-Streaming is Microsoft's streaming speech-to-text model, transcribing audio in 60 languages with automatic language detection.
### microsoft / mai-transcribe-2-streaming/realtime
Stream live audio over a WebSocket to MAI-Transcribe-2-Streaming, Microsoft's streaming speech-to-text model for 60 languages.
Creative Engineer at fal. gokaygokay wrote the seven prompts and generated every clip in this guide.
Hundreds of production-ready image, video, and audio models behind one API.
## Related articles
### How to Use GPT Image 2 in 2026?
A practical guide to using GPT Image 2 on fal, covering playground and API usage, prompting tactics, parameters, pricing, and best practices.
### How to Use FLUX AI: Prompts, Settings, and Practical Tips for Better Images
A practical guide to FLUX model selection, prompt engineering, settings, and common mistakes.
### Seedance 2.0 vs. Veo 3.1: What's The Difference?
A detailed comparison of ByteDance's Seedance 2.0 and Google DeepMind's Veo 3.1 video generation models.