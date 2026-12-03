---
layout: post
title: "Inside Your Phone's Camera: From Light to JPEG"
date: 2026-12-03 20:40:00+0600
description: Shutter, sensor, the Bayer colour filter, demosaicing, gamma and JPEG compression, step by step. Part 4 of How a Camera Sees.
tags: computer-vision photography
categories: how-a-camera-sees
related_posts: false
toc:
  sidebar: left
---

## Your camera guesses two thirds of every photo

A "12 megapixel" phone camera does not measure 12 million colours. Each of its pixels measures just **one** colour, red, green or blue, and the other two are **guessed** from the neighbours. That is one of several surprising steps between light hitting the lens and a JPEG landing in your gallery.

This is **Part 4**, the last part of _How a Camera Sees_, a series on Andreas Geiger's Computer Vision course at the University of Tübingen. It covers section 2.4 of Lecture 2, _Image Sensing Pipeline_. [Part 3]({% post_url 2026-12-03-light-materials-lenses %}) followed the light up to the lens. Now we go inside the camera body.

## The whole pipeline at a glance

The lecture splits the journey into three stages:

{% include figure.liquid loading="eager" path="assets/img/how-a-camera-sees/pipeline.png" class="img-fluid rounded z-depth-1" zoomable=true caption="From light to JPEG: the camera body lets light in, the sensor chip measures it, and the image processor cleans it up." %}

1. **Physical light transport:** the lens focuses the light, the aperture sets how much comes in and the shutter sets for how long. Nothing is digital yet.
2. **Photon measurement:** the sensor turns light into electric charge, the **gain** (ISO) amplifies it, and the **ADC** (analog-to-digital converter) turns it into whole numbers. Saved at this point, the data is a **RAW** file: unprocessed, with 12 to 14 bits per pixel, which leaves lots of room for editing.
3. **Image signal processing (ISP):** a chip fills in missing colours, removes noise, fixes colours (**white balance** makes white look white under yellow indoor light), applies gamma and compresses the result into a **JPEG**.

One consequence matters for computer vision: the numbers in a JPEG are **not pure measurements of light**. White balance, gamma and compression have all changed them. Methods that need the true amount of light, such as recovering shape from shading, should use RAW images or at least undo the gamma.

## Shutter: how long the light gets in

The shutter opens and closes to expose the sensor for a set time, the **exposure time** or shutter speed. Like catching rain in a bucket, the longer it stays open, the more light you collect. Typical values run from 1/4000 s to 30 s, and doubling the time doubles the light.

- **Too long:** the image is **overexposed** (bright parts turn pure white), and anything that moves smears into **motion blur**.
- **Too short:** the image is **underexposed** and dark. Brightening it afterwards with more gain also amplifies the **noise**.

A **focal plane shutter** sits right in front of the sensor and uses two curtains: the first opens, the second closes. Most digital cameras combine this **mechanical** shutter with an **electronic** one, which simply resets the pixels and reads them out; phones use only the electronic kind. Many electronic shutters read the sensor **one row at a time**. If something moves fast during that time, it comes out bent: the **rolling shutter effect**, which makes propellers look curved and fast-panned video wobble.

Shutter, aperture and gain together form a trade-off that photographers call the exposure triangle. Each one buys more light at a cost: a longer shutter means more blur, a bigger aperture means less depth of field (Part 3), and a higher gain means more noise.

## Sensor: counting photons

Each pixel of the sensor is like a tiny **bucket**. Its photodiode turns arriving photons into electrons, which collect in the bucket during the exposure. Too much light and the bucket overflows: the pixel **saturates** and shows pure white.

There are two ways to read the buckets out:

- **CCD** sensors pass each pixel's charge from pixel to pixel, like a bucket line, to a single output where it becomes a voltage. They give clean images but are slower, more power-hungry and more expensive.
- **CMOS** sensors convert charge to voltage **inside every pixel**. They are faster, cheaper and use less power, and they are now the standard in phones and almost every other camera.

Why are **bigger sensors** less noisy? Light arrives randomly, like raindrops, so the photon count always wobbles by about its **square root**. A small pixel that catches 100 photons wobbles by about 10, a 10% error. A large pixel that catches 10,000 photons wobbles by about 100, only 1%. Bigger pixels catch more light, so the noise is a smaller share of the signal. That is why a full-frame camera (36 × 24 mm sensor) beats a phone in the dark.

## Colour: the Bayer filter and demosaicing

A pixel only counts photons. It cannot tell what colour they were. The fix is a tiny **colour filter** on top of every pixel, so that each pixel sees only red, only green or only blue light. The most common layout is the **Bayer pattern**, which repeats a $$2 \times 2$$ tile of green, red, blue and green.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/bayer.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Left: the Bayer pattern. Right: a red pixel borrows its missing green and blue values from the pixels around it." %}

The pattern has **twice as many green** pixels as red or blue, because human eyes are most sensitive to green and see most brightness detail there.

Each pixel now knows only one colour, so the other two are filled in from the neighbours. This step is called **demosaicing**. The simplest version averages the nearest pixels of each missing colour. A red pixel has green neighbours above, below, left and right, and blue neighbours on its four corners, so in the example above:

$$
G = \frac{100 + 110 + 90 + 100}{4} = 100 \qquad\qquad B = \frac{40 + 60 + 50 + 50}{4} = 50
$$

The pixel becomes $$(R, G, B) = (200, 100, 50)$$, with only the 200 actually measured. Averaging works well because neighbouring pixels usually have similar colours. At sharp edges and fine stripes it can go wrong, leaving coloured fringes or strange patterns called **moiré**. Better algorithms follow the direction of edges, and modern phones often use neural networks. The filter also throws away about two thirds of the light, which is why many industrial and robotics cameras are black and white.

### How each pixel's value is computed

How strongly a red pixel reacts depends on the colour (wavelength $$\lambda$$) of the light. The lecture writes the red value as

$$
R = \int L(\lambda) \, S_R(\lambda) \, d\lambda
$$

In words: for every wavelength, multiply **how much light arrives**, $$L(\lambda)$$, by **how sensitive the red pixel is** to it, $$S_R(\lambda)$$, and add everything up. Green and blue work the same way with their own curves. The sensitivity curves come from the sensor's manufacturer, and they differ slightly between cameras, which is why two cameras show the same scene in slightly different colours.

### Colour spaces

The same colours can be described in different ways, called **colour spaces**. **RGB** stores red, green and blue. **L\*a\*b\*** stores lightness plus two colour axes (green to red, blue to yellow). **HSV** stores hue (which colour), saturation (how vivid) and value (how bright). Picking the right one can make a task much easier: in the hue channel of HSV, for example, a purple flower stands out sharply from green leaves, while in R, G or B alone it does not.

## Gamma: spending storage where your eyes look

An 8-bit image has only **256 brightness levels**. Human eyes notice small changes in **dark** areas far more than in bright ones: going from 1 candle to 2 in a dark room is obvious, while going from 100 to 101 is invisible. Spreading the 256 levels evenly would waste many on bright tones and leave too few for shadows, giving visible stripes (banding) in dark areas.

So before storing, the camera applies a curve that **gives more levels to dark tones**:

$$
Y' = Y^{1/\gamma} \qquad (\gamma \approx 2.2)
$$

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/gamma.png" class="img-fluid rounded z-depth-1" zoomable=true caption="With gamma, the darkest 10% of real brightness is stored with 35% of the available levels." %}

For example, a very dark value $$Y = 0.01$$ is stored as about 31 out of 255 instead of 3, while the middle value $$Y = 0.5$$ becomes 186. When the image is displayed, the curve is undone with $$Y = Y'^{\gamma}$$. The rounding errors end up where your eyes cannot see them.

This is also the reason for the warning earlier: a JPEG pixel value of 128 is **not** half as bright as 255. Undo the gamma and it is $$(128/255)^{2.2} \approx 0.22$$, only about a fifth.

## Compression: how a JPEG gets small

The last step shrinks the file. JPEG does it in four moves:

1. **Brightness before colour.** Eyes notice brightness detail much more than colour detail, so brightness is kept sharp and colour is stored at lower resolution.
2. **Small blocks.** The image is cut into $$8 \times 8$$ pixel blocks, each handled on its own.
3. **A recipe of patterns.** Each block is described as a mix of 64 standard wave patterns, from flat to finely striped, using the **discrete cosine transform (DCT)**. Most real blocks are smooth, so a few patterns carry almost everything. (The lecture notes that for natural images the DCT is close to PCA, the best possible set of patterns.)
4. **Round off the small stuff.** Tiny amounts of the detailed patterns are rounded to zero, which is where the space is saved. The remaining numbers are stored efficiently with **Huffman codes**: common numbers get short codes, like the letter E in Morse code.

Compress too hard and too much detail is rounded away: the $$8 \times 8$$ blocks start to show as visible squares. Newer methods train **neural networks** to compress images even further at the same quality.

## Key ideas

1. **Three stages.** The camera body lets light in, the sensor measures it (RAW), and the image processor turns it into a JPEG.
2. **Every exposure is a trade-off.** Shutter time, aperture and gain each add light at a cost: blur, shallow focus or noise.
3. **Bigger pixels, less noise.** Photon noise grows with the square root of the light, so catching more photons gives cleaner images.
4. **Two thirds of the colour is guessed.** The Bayer filter gives each pixel one colour; demosaicing fills in the rest from the neighbours.
5. **JPEG values are not light.** Gamma and compression change them, so undo gamma (or use RAW) before doing physics with pixels.

## The whole series

That completes Lecture 2, _Image Formation_. Here is the series in order:

- [Part 1a: Points, Lines and Infinity]({% post_url 2026-12-03-points-lines-infinity %}): homogeneous coordinates.
- [Part 1b: Moving Shapes]({% post_url 2026-12-03-moving-shapes-homography %}): transformations and the homography.
- [Part 2: From 3D World to 2D Pixel]({% post_url 2026-12-03-from-3d-world-to-2d-pixel %}): the camera model $$\mathbf{P} = \mathbf{K}[\mathbf{R} \mid \mathbf{t}]$$.
- [Part 3: Light, Materials and Lenses]({% post_url 2026-12-03-light-materials-lenses %}): brightness, focus and depth of field.
- Part 4: Inside Your Phone's Camera (this post).

## Credits and further reading

This post follows section 2.4 of Lecture 2, _Image Formation_, in Prof. Andreas Geiger's Computer Vision course at the University of Tübingen. The diagrams are my own.

- [Computer Vision course page, with slides and lecture notes](https://uni-tuebingen.de/fakultaeten/mathematisch-naturwissenschaftliche-fakultaet/fachbereiche/informatik/lehrstuehle/autonomous-vision/lectures/computer-vision/) (University of Tübingen)
- [Richard Szeliski, Computer Vision: Algorithms and Applications](http://szeliski.org/Book/), chapter 2.3 on the digital camera
