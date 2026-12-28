---
name: ui-smells
description: Detect, prevent, and refactor common AI-generated UI smells.
  Use when designing, reviewing, or refactoring user interfaces.
---

# LLM UI Smells & How to Avoid Them

> *"The worst thing you can have in cinema is an unmotivated camera move. If you're panning across a scene, you better be following something moving through it, and that thing must have importance to the story. Otherwise, it's just 'Look at me, I'm a director' bullshit. A dolly-zoom that doesn't convey vertigo is just a director showing off a trick."*

The exact same sickness has infected AI-generated software. LLMs constantly inject the digital equivalent of unmotivated camera moves: scroll parallax for the sake of parallax, ambient glowing purple orbs, glassmorphism blur filters, and gratuitous metadata eyebrows.

## The Core Philosophy: The Motivated Move

In filmmaking, camera placement, lighting, and movement exist solely to serve the narrative and orient the audience. In UI/UX design, visual flourish and layout exist solely to **orient the user, communicate state, and reduce cognitive friction**.

* **Slop:** Adding an animated gradient border, a glowing backdrop blur, a pulsing green dot, and a monospace eyebrow because "it looks like modern software."
* **Craft:** Asking, *"Does this flourish communicate a state change or guide attention to a high-priority action?"* If the answer is no, it is unmotivated. Cut it.

If an element does not help a user understand what the tool does, where they are, or what action to take next, it is visual noise.

## Applying This Skill

* **Designing:** Establish the user's task and information hierarchy. Apply the smell taxonomy as design constraints.
* **Refactoring:** Inspect the existing interface, identify concrete smells, and apply their corresponding fixes while preserving functionality and accessibility.
* **Verifying:** Review the resulting interface against the final checklist.

## The Taxonomy of UI Smells

### Smell 1: Monospace "Eyebrows" & Tactical Furniture

* **The Smell:** A tiny, uppercase, tracking-spaced, monospace label stamped above every single header or card:
  `01 — FUNCTION, NOT FORM // ACTIVE | 37 UNITS` or `// SYSTEM STATUS: OPTIMAL`.
* **The Fix:** Remove the eyebrow. If the header alone (`Project Settings`) communicates what the section is, you don't need `// 02 — CONFIGURATION MODULE`.

### Smell 2: Context Leakage in Copy & Headers

* **The Smell:** The UI constantly explains its own backend, architecture, or prompt parameters to the end user:
  * *"Built with Hugo. Written from Neovim."*
  * *"All files processed locally in your browser for privacy."* (on an internal utility)
  * *"One campus. One app."* (leaking the executive client brief)
  * *"Real services, no mocks."* (in code or test descriptions)
  * *"Your upload is in the queue."* / *"Not processed yet."* (the server's state, not the person's)
  * `[Save 3 contacts as known people]` (a database field, `relation: known`, turned into a label)
* **The Fix:** Audit every string through the user's eyes. Does the person using this tool care about your build tool or architectural constraints? If not, delete it.

### Smell 3: Pulsing Badges & Fake Telemetry

* **The Smell:** Pulsing neon green or blue radar dots beside labels that have no reason to pulse:
  * An `ACTIVE` badge on a student ID profile that is *always* active while logged in.
  * A `VERIFIED` pill next to an internal system logo.
  * `LIVE`, `SYNCED`, or `SYSTEM READY` badges on static pages.
* **The Fix:** Badges are for **exceptional state changes** (e.g., `DISCONNECTED`, `ERROR`, `SYNCING (3 items left)`). If a state is normal and perpetual, do not display a badge. Never animate a badge unless it represents an in-flight background process.

### Smell 4: The Generic Purple / Aurora Monoculture

* **The Smell:** An unprovoked `#6366f1` / `#8b5cf6` indigo/violet primary button, 135° diagonal gradients, and giant blurry gradient "aurora" blobs in the background.
* **The Fix:** Ground your palette. Use high-contrast neutrals with a single, deliberate, brand-specific accent color. Never use a gradient where a flat, confident solid color works better.

### Smell 5: "Fingernail" Cards & Card Inception

* **The Smell:** Cards featuring a curved notch or colored pill tab sticking out of the top edge ("fingernails"), or nesting cards inside cards inside cards inside a `repeat(auto-fit, minmax(280px, 1fr))` grid. A typical repeated card style is `border border-slate-200 rounded-xl p-4 shadow-sm`.
* **The Fix:** Separate content with spacing, divider rules, or subtle typographic hierarchy. Establish priority: make the primary workspace large and asymmetric; make secondary details compact.

### Smell 6: Emoji & Icon Over-Decoration

* **The Smell:** Every header, navigation link, and bullet point has an emoji prefix:
  * `🚀 Fast Performance`
  * `✨ Smart Workflows`
  * `💡 Pro Tip`
* **The Fix:** Ban emojis in UI controls and headings entirely. If an action or navigation item needs an icon, use a consistent, single-weight icon set (e.g., Lucide, Phosphor, Heroicons) and ensure the icon adds clarity, not just color.

### Smell 7: Performative Marketing Copy ("Study-Group Slop")

* **The Smell:** Every screen reads like an insecure startup landing page:
  * Verbs: *Elevate, Supercharge, Unleash, Streamline, Empower, Unlock, Transform.*
  * Taglines: *"Experience the power of task management with our cutting-edge intuitive interface."*
  * Empty syntactical formulas: *"It's not just a dashboard — it's your command center."*
  * Login screens with seven slogans: *"YOUR LANGUAGE SPACE — Thoughtful practice. Your pace. Your progress. Sign in to pick up where you left off."*
  * A hint beside a button that repeats the button: `[Add a reference]` *"Add a reference to something whose value you know, then type its value."*
  * A disabled button labelled with an instruction: `[Select items to import]`
* **The Fix:** Write literal, humble, human copy:
  * Bad: *"Supercharge your team's velocity with next-generation issue tracking."*
  * Good: *"Assign bugs, track progress, and ship updates."*
  * Bad: *"Welcome back, Alex! ✨ Ready to unleash today's potential?"*
  * Good: *"Projects"* or *"Open Tasks"*.
  * Bad: `[Add a reference]` with a sentence explaining it.
  * Good: `[Add a known value]` and no sentence.

### Smell 8: The Second-Order "Tasteful AI" Trap

* **The Smell:** In an attempt to avoid generic Tailwind purple, the LLM over-corrects to a predictable "indie-hacker aesthetic":
  * Background: Warm oatmeal / cream paper (`#FBF9F5`)
  * Typography: High-contrast editorial serif (Fraunces, Playfair, Cormorant) paired with JetBrains Mono
  * Accents: Terracotta, clay, or sage green
  * Decorative double slashes (`//`) on tech headings
* **The Fix:** Match the design language to the actual medium and problem domain. An enterprise inventory tracker shouldn't look like a 19th-century apothecary catalogue.

## The Filmmaker's Rulebook: Quick Checklist

Before shipping any UI screen or component, run it through this audit:

| Check | Pass Condition | Red Flag |
| :--- | :--- | :--- |
| **Motivation** | Every animation, gradient, and border exists to communicate state or hierarchy. | "It looked too plain without it." |
| **Eyebrows** | Monospace tags and numbers are only used for genuine terminal output or serial numbers. | `01 // OVERVIEW - ACTIVE` above an H2. |
| **Telemetry** | Badges and status pills only appear for dynamic, critical, or non-default states. | Pulsing green dots on static things; `Verified` badges on internal apps. |
| **Leakage** | User-facing copy discusses the user's task, not the developer's tech stack or prompt history. | *"Processed client-side in browser"* or *"Built with modern React hooks"*. |
| **Copy Voice** | Direct, plain-spoken, functional nouns and verbs. | *Elevate, Unleash, Supercharge, Seamless, Intuitive, Empower*. |
| **Containers** | Whitespace and type contrast structure the layout. | 12 identical rounded bordered cards on a rigid grid. |
| **Iconography** | Clean, monochrome or single-palette icons with dedicated functional meaning. | Emojis (`✨`, `🚀`, `🔥`) decorating headers and buttons. |
| **Palette & Design Language** | High-contrast neutrals, a deliberate brand-specific accent color, and a visual language suited to the medium and problem domain. | Unprovoked purple auroras or generic cream, serif, and terracotta styling. |

## Summary Rule

> **If a design choice only exists to announce that the creator knew how to make it, delete it.**
>
> Build tools that get out of the way. Make every pixel motivated.
