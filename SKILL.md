---
name: static-ad-studio
description: Make designer-quality static image ads for Meta from a brand's real product and customer photos, laid out locally in HTML and CSS, with no paid image-generation credits. Picks one real reference ad and mirrors it element by element, checks every price and claim against the live site, cuts products out cleanly, and judges each ad at full size before showing it. Use for "make static ads", "image ads", "statics for this product", "recreate this ad layout for us".
---

# Static ad studio

Statics that look made by a designer, show only real products and real people, and say exactly what the live website says. Everything runs locally: real photos, an HTML/CSS layout, headless Chrome to render, and a free on-device cutout tool on macOS. No image-generation credits.

Hand-built HTML statics have a known failure: they look like a template or "made by an agent". This skill exists to avoid that, and the three things that avoid it are a real reference ad mirrored closely, real photography, and proper type and texture.

## When to use

- A brand needs a batch of static image ads for Meta (feed 4:5, square, or story 9:16).
- Someone sends a reference ad and says "make one like this for us".
- A winning video needs static versions in new layouts.

For choosing which formats to make, see [ad-format-library](https://github.com/vishant-art/ad-format-library). For every line of text on the image, run [plain-english-copy-gate](https://github.com/vishant-art/plain-english-copy-gate). For page-level design tells, [ai-design-tells-gate](https://github.com/vishant-art/ai-design-tells-gate) lists the signs that make design look machine-made.

## Inputs you need (ask once, at the start)

- **Clean product photos** of every item that appears in the ad, including free gifts: high resolution, no text on them. Brand site images are often finished ads or AI-made. Do not use those as "the product".
- **Real customer photos** (before and after, reviews, unboxing) with the customer's consent.
- **The live offer, read today** from the product page and the checkout: prices, bundle prices, gift thresholds, review count and rating.
- **The reference ads**: the brand's own reference board if it has one, its own winning ads, and any screenshots the founder likes.
- What the brand said about quality on the last call ("more premium", "too busy", "looks fake").

If an item has no real photo, leave it out or show it in a small photo card cropped from a real image. Never draw or generate it.

## Method

### 1. Pick 5-10 concepts, all different

Each concept says a different thing to a different buyer: hook-first, proof-first (before and after, timeline, review), offer-first (price anchor, gift stack, bundle), education-first (how it works, myth). Five redesigns of one idea count as one concept. Meta groups ads that look alike and treats them as one.

Start from account data: which formats and offers already sell. A new version of a winner keeps the winner's message and product look in a **different layout**, so Meta treats it as a new ad.

Make one ad at a time. Finish and check it, then start the next.

### 2. Choose the reference first, then write the brief from it

Reference order: (1) the founder's own reference screenshots, (2) the brand's reference board, (3) the brand's own winning ads, (4) a live ad found in the Ad Library (see [`competitor-ad-research`](https://github.com/vishant-art/competitor-ad-research)). Only if none fits, pick a layout from `references/layouts.md` and then find one live ad in that layout.

Then list the reference's elements one by one: background, product arrangement, small tag, headline lines, sub line, pill or button, logo position, text count. The brief keeps all of them and swaps in only this brand's product, words and offer.

Rules:
1. Add nothing the reference does not have: no extra customer photos, steps, callouts or benefit lists.
2. If the concept needs a layout the reference does not have, pick another reference. Never force a mismatched one.

Why: in one batch the reference was a product-only ad and the brief asked for a three-customer steps layout. The output had nothing in common with the reference and looked generic. The reference is the layout. The brief mirrors it.

### 3. Count the text pieces (clutter rule)

Count the text pieces in the reference and stay at or under it. Usually 3-5 short pieces, each readable in one second on a phone, with the headline clearly dominant.

Write down what to leave out: "no benefit list, no badges, no second product title, no logo strip".

Why: a gift-stack ad whose reference had about 5 text pieces came out with about 15 (eight benefit bullets nobody asked for). It read as cluttered and was rejected.

### 4. Check every line of copy

Every headline, label, sticker and pill:
1. **Sounds like a person.** No "It's not X, it's Y", no rhetorical questions, no stacked one-word sentences ("No mess. No fuss."), no ad-speak like "elevate" or "glow up your routine". Run [plain-english-copy-gate](https://github.com/vishant-art/plain-english-copy-gate).
2. **Local-language lines** (for example Hinglish): write them the way a real buyer would tell a friend, a little funny, using the exact family or slang words the brand gives you.
3. **Every fact traces to the live page today:** price, gift, discount, rating, review count. If two pages disagree (two review counts), use the one you can defend and flag it to the brand. Never invent a rating.
4. **No claims the label or site does not make** ("vegan", "clinically proven", "3 peptides").

### 5. Prepare the photos

**Cutouts.** Cut products and people out with the free on-device tool (macOS 14 or later only; on Windows or Linux use any background remover, then run the same check):

```
swift scripts/lift.swift product_photo.jpg product.png
python3 scripts/cutout_check.py product.png --target-height 900
```

`lift.swift` uses Apple's Vision subject lifting. It keeps the real pixels; nothing is redrawn. `cutout_check.py` (needs Pillow: `python3 -m venv .venv && .venv/bin/pip install pillow`, then run it with `.venv/bin/python`; a plain `pip install` is refused by Homebrew Python) reports whether the product runs into the edge of the source photo (a flat cut on a round tube), whether the cutout is big enough for its box in the ad, and how wide the soft fringe is. It also writes a copy on bright green. Open that copy and look at every edge.

Rules:
- Cut from the largest, cleanest image you have. An old small cutout with a sliced edge looked cropped next to a whole product and had to be redone.
- Never use a cutout that fails the edge check.

**Real people stay real.** Use the brand's own customer photos and frames from its creator videos (captions cropped off). If any tool touches a photo of a person (upscaling, background removal, layout generation), compare the face with the original at full size. AI layout tools regenerate faces even when told not to: in one case all three customer photos came back beautified and one was invented. Swap any changed face back to the real frame.

**Texture.** A flat colour background reads as a template. Use a real photo as the scene (the brand's own shoot, a surface, a room), or at least a subtle real texture or grain. Products need a contact shadow and a colour match to the scene so they sit in it rather than float over it.

### 6. Build the layout in HTML

Start from `examples/template.html` (1080 x 1350, 4:5 feed). It has colour variables, a photo scene, light grain, a product slot with a contact shadow, and a safe-zone guide (add `?guides` to the URL when previewing). `examples/scene.jpg` and `examples/product.png` are plain placeholders so the template renders straight away: `bash scripts/render.sh examples/template.html test.png`. Replace both with real photos.

- Use the brand's real fonts if you have the files. Two typefaces at most.
- Keep all text and the product inside the safe zone: clear of the top 8%, the bottom 10% and 5% on each side.
- **Alignment:** pick one centre line. In the browser, measure each element with `getBoundingClientRect()` and confirm the headline, sub line, product and button share the centre, and side elements are symmetric. Say so with the numbers before you show the ad.
- Seasonal mood without generated images: crop real festival props (lamps, flowers, lights) from the brand's own approved creative, fade their edges with a mask, and keep them clear of text.

Render:

```
scripts/render.sh ad.html ad_1080.png 1080 1350 1   # upload file
scripts/render.sh ad.html ad_master.png 1080 1350 2 # 2160 x 2700 master for zoomed checks
```

### 7. Checkout and cart layouts

For "order summary" or "free items in my cart" statics:
1. Build a real cart on the brand's site. Add to cart only. Never place an order.
2. Open the real checkout and read the exact lines, prices, automatic discounts and total.
3. Rebuild the screen in HTML at 2x: full-bleed like a phone screenshot, the real checkout header and offer bar dimmed and lightly blurred behind, the bottom sheet with the real lines, hand-drawn circles around the free prices and the total, and the reference's caption line.
4. Empty the test cart afterwards.

Do not use a generic blurred photo behind it; it looks fake. Never capture or reuse auto-filled names, addresses or phone numbers. Take screenshots of the browser tab only, never of the whole screen.

### 8. Check at full size, yourself

Open the master at 100% and check, then fix, before anyone else sees it:

1. Every label: brand spelling, product name, no broken or garbled text.
2. Every price and offer matches the live page today.
3. Every arrow or callout points at the right item; every free item named is shown.
4. Before and after: same framing on both halves, real photos, sharp skin, faces unchanged from the originals.
5. Nothing important near the edges; all text in the safe zone.
6. The background is a real scene or texture, unless the reference is flat by design.
7. Products sit in the scene: contact shadow, matching warmth.
8. Text count at or under the reference's.
9. Side by side with the reference: would someone see they share a layout?

State a score out of 10 and the remaining honest flaws. Do not ask the person "is it good?". The check is your job; their review comes after it.

### 9. Deliver

- Save the 1080 file for Meta and the 2x master.
- View in a browser at fit-to-window. A high-density screen at "actual size" shows a crop and misleads.
- Upload to Meta only after the brand approves. Create the ad paused, in the ad set where statics already sell, with the Advantage+ AI creative features off (see [meta-ad-hygiene](https://github.com/vishant-art/meta-ad-hygiene)).

## Optional: AI layout tools

Paid AI ad generators can draft a layout from a reference. If you use one, treat the output as a layout sketch only: they omit or misplace items, add small label typos and benefit claims, and redraw faces and packaging. Always rebuild or repair locally with real photos, re-run every check in step 8, and tell the person the credit cost before spending. When a real product photo is attached, do not describe its packaging in words ("tube", "jar", "bottle"): shape words fight the photo and the tool invents a wrong shape.

## Common traps

- Writing the brief first and finding a reference afterwards.
- A flat beige background with a floating cutout: the "template" look.
- Using images from the brand's site that are already ads or AI-made.
- A cutout with one flat side from a cropped source photo.
- Copy with a price from last week's sale.
- Letting any tool touch a customer's face without checking it after.
- Checking only the 1080 preview, where small text errors do not show.

## Worked example (example brand and numbers)

Brief: three statics for a body lotion, offer "buy 2, get a free travel pouch" live on the site at Rs 1,198 for two.

1. Concepts: gift stack (offer-first), before and after with a real customer (proof-first), copy-led founder note (voice).
2. Gift stack reference: a live ad with the bundle on a coloured surface, one headline, one pill, logo at the foot; 4 text pieces. Elements listed one by one.
3. Copy: headline "Two lotions, one free pouch", pill "Rs 1,198 for two", both checked against the product page and the cart that morning.
4. Photos: lotion and pouch cut out with `lift.swift`; the pouch failed the edge check (cut off at the right), so a second photo was used. Both passed.
5. Built from the template: real bathroom-shelf photo from the brand's shoot as the scene, grain at 8%, contact shadows, brand serif for the headline.
6. Alignment measured: headline, products and pill centres all at x = 540 ± 2.
7. Full-size check: 8/10. Flaw left: the shelf photo is slightly soft top left, outside the text area.

## What good output looks like

- One named reference per ad, and a list showing each of its elements mirrored.
- Only real products and real people; any face matches its original.
- Every price, gift and rating traced to the live site with the date checked.
- 3-5 text pieces, all inside the safe zone, all through the copy gate.
- A 1080 file and a 2x master, a score, and the honest remaining flaws.
