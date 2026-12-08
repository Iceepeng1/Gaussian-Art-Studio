# Gaussian Art Studio
A fun demonstration of randomness through spary paint and the Gaussian random distribution


**An interactive 3D exploration of Gaussian randomness**

Developed using Godot 4.7 and GDScript as part of the Advanced Computer Graphics course in the MSc Game Studies and Engineering programme at the University of Klagenfurt.

## Project Overview

Gaussian Art Studio is an interactive 3D spray-painting application that explores how normally distributed random variables can be used in computer graphics, procedural generation, and simplified physical simulations.

Rather than presenting Gaussian randomness exclusively through a traditional scatter plot, this project integrates mathematical visualisation into a creative, interactive environment.

Users can paint on a virtual canvas, experiment with different Gaussian distributions, compare random number generators and observe how overspray behaves as it falls and accumulates on the studio floor.

## Live Demo

**Browser version:** https://iceepeng1.github.io/Gaussian-Art-Studio/ 

**Development environment:** Godot 4.7, Compatibility renderer

## Screenshots

### Scientific Comparison Mode

![Gaussian distribution comparison](docs/screenshots/comparison-mode.png)

Comparison of 600 samples per generator with a standard deviation of 0.22 and a shared display scale of 0.85. Blue represents Godot's built-in generator, while green represents the custom Box–Muller implementation.

### Interactive Painting Mode

![Interactive Gaussian spray painting](docs/screenshots/painting-mode.png)

Creative exploration of Gaussian randomness using multiple paint colours, adjustable spray distributions and persistent overspray that accumulates across the studio floor.

## Assignment Objectives

The original assignment required the implementation of a pseudo-random number generator that:

- Produces two-dimensional normally distributed random variables.
- Uses the Box–Muller Transform.
- Visualises the first n generated vectors.
- Enables comparison with a built-in Gaussian random number generator.

The project extends these objectives by applying Gaussian randomness to an interactive painting system and a simplified simulation of falling paint droplets.

## Key Features

- Interactive 3D painting environment with a canvas and easel.
- Custom Box–Muller Gaussian generator.
- Godot's built-in Gaussian generator for comparison.
- Adjustable standard deviation and sample count.
- Independently configurable paint colours for each generator.
- Dual mouse-button painting using different generators.
- Persistent canvas and floor painting.
- Animated overspray with Gaussian-distributed horizontal velocities.
- Position-dependent directional scattering around the canvas.
- Dedicated scientific comparison mode.
- Studio reset functionality.

## Controls

| Control            | Function                                                |
| ------------------ | ------------------------------------------------------- |
| Left mouse button  | Paint using the selected generator                      |
| Right mouse button | Paint using the alternative generator                   |
| Generator selector | Select the primary Gaussian generator                   |
| Spread slider      | Adjust the standard deviation of the spray distribution |
| Samples slider     | Adjust the number of generated samples per burst        |
| Colour picker      | Change the selected generator's paint colour            |
| Compare / C key    | Visualise and compare both generators                   |
| Clear              | Reset the canvas, floor and active droplets             |

## Mathematical Implementation

### Box–Muller Transform

The custom Gaussian generator transforms two uniformly distributed pseudo-random values into two independent standard normally distributed values.

Given two uniform random variables, u1 and u2:

```text
r = sqrt(-2 × ln(u1))
θ = 2π × u2

z1 = r × cos(θ)
z2 = r × sin(θ)
```

The resulting vector is scaled by the desired standard deviation and translated by the specified mean:

```text
result = mean + Vector2(z1, z2) × sigma
```

Godot's uniform pseudo-random number generator provides the initial random values. The Box–Muller transformation itself is implemented explicitly in GDScript.

The generator is implemented as an independent, reusable class, allowing the same mathematical functionality to be applied in multiple parts of the simulation.

### Spatial Spray Distribution

Each paint burst generates a set of two-dimensional Gaussian offsets relative to the user's aiming position.

The standard deviation controls how concentrated or dispersed the resulting spray pattern becomes.

Droplets falling within the canvas boundaries are applied directly to its paint texture. Droplets outside these boundaries become falling overspray.

### Gaussian Velocity Distribution

Gaussian randomness is also used to determine the horizontal velocities of falling droplets.

The mean velocity controls the general direction of movement, while the standard deviation controls the variation between individual droplets.

The mean Z velocity changes according to how far a droplet misses the sides of the canvas. Droplets passing further beyond the canvas edges are more likely to travel behind it, while other missed droplets predominantly scatter towards the front.

Vertical movement is calculated separately using gravitational acceleration.

This creates a simplified approximation of spray behaviour without requiring a computationally expensive fluid or particle physics simulation.

### Scientific Comparison

The comparison mode generates the selected number of samples from each generator:

- **Blue:** Godot's built-in Gaussian generator.
- **Green:** Custom Box–Muller generator.

Both sample sets use the same mean and standard deviation.

A shared visualisation scale ensures that the generated vectors fit within their respective display areas while preserving their relative spatial distributions.

The comparison mode separates mathematical visualisation from the additional physical and artistic behaviours of the painting simulation.

## Software Architecture

The project separates mathematical generation, interaction, rendering and simulation into independent components.

| Component          | Responsibility                                                              |
| ------------------ | --------------------------------------------------------------------------- |
| Gaussian Generator | Generates normally distributed 2D vectors                                   |
| Spray Controller   | Handles user input, aiming, sample generation and droplet creation          |
| Paint Canvas       | Converts canvas coordinates into texture coordinates and stores paint marks |
| Paint Floor        | Stores floor paint and manages texture updates                              |
| Paint Droplet      | Calculates falling motion and landing behaviour                             |
| Studio UI          | Manages controls, parameters and comparison information                     |
| Gaussian Test      | Performs statistical validation of both generators                          |

This modular structure allows the Gaussian generator to be reused independently of the visual application and makes individual components easier to test, modify and extend.

## Statistical Validation

Both Gaussian generators were tested using 10,000 samples with an expected mean of (0, 0) and a standard deviation of (1, 1).

| Measurement          | Expected | Built-in | Box–Muller |
| -------------------- | -------: | -------: | ---------: |
| Mean X               |   0.0000 |  -0.0047 |     0.0097 |
| Mean Y               |   0.0000 |  -0.0065 |     0.0133 |
| Standard deviation X |   1.0000 |   1.0017 |     1.0066 |
| Standard deviation Y |   1.0000 |   1.0077 |     1.0099 |

Both generators produced means close to zero and standard deviations within approximately 1% of the expected values.

These results are consistent with the expected properties of a standard normal distribution, although mean and standard deviation alone do not establish normality or statistical independence.

## Design Decisions and Optimisation

Several design decisions were made to balance mathematical accuracy, visual quality, maintainability and performance:

- Separating Gaussian generation from its visual applications.
- Reusing the same generator for spatial offsets and horizontal velocities.
- Using image textures for persistent paint instead of maintaining individual objects for every painted dot.
- Batching texture updates to reduce unnecessary rendering operations.
- Calculating gravitational movement directly instead of using individual rigid-body physics simulations.
- Limiting the number of simultaneously active falling droplets.
- Using a shared comparison scale rather than independently scaling the two distributions.

These decisions support the project's intended deployment as a browser-based interactive application.

## Known Limitations

- The spray simulation is a mathematical approximation rather than a physically accurate aerosol or fluid simulation.
- The number of simultaneously animated droplets is limited to 200. Additional overspray droplets may be discarded when this limit is reached.
- Floor paint distributions are influenced by starting positions, directional velocities, canvas boundaries and falling time, and are therefore not necessarily normally distributed.
- Individual samples may visually overlap in comparison mode.
- Performance may vary across browsers and devices.

## Running the Project

### Browser

Open the GitHub Pages demo using a compatible browser.

### Godot Editor

1. Download or clone this repository.
2. Open Godot 4.7.
3. Import the `project.godot` file.
4. Run the main ArtStudio scene.

The project uses the Compatibility renderer to support web deployment.

## Development Process and AI Assistance

This project was developed through an iterative, AI-assisted programming workflow combining human-led conceptual design, technical decision-making, implementation, testing and debugging with AI-supported programming and mathematical explanations.

### Developer Contributions

My contributions included:

- Developing the original concept of an interactive spray-painting application as an alternative to conventional Gaussian visualisation.
- Designing the studio environment, interaction model and user experience.
- Proposing persistent overspray and floor painting.
- Identifying opportunities to apply Gaussian randomness beyond the original spatial distribution.
- Proposing directional velocity distributions and considering how the canvas should influence overspray behaviour.
- Designing dual mouse-button interaction to enable direct experimentation with both generators.
- Contributing to architectural discussions through questions, alternative approaches and proposed refinements.
- Implementing and integrating scripts within Godot.
- Debugging, testing and iteratively adjusting the application.
- Evaluating visual behaviour, usability and the balance between simulation complexity and performance.

### AI Contributions

ChatGPT was used as a programming tutor and technical collaborator to support:

- Mathematical explanations of Gaussian distributions and the Box–Muller Transform.
- Proposed software architecture and implementation strategies.
- GDScript examples and code generation.
- Debugging and error interpretation.
- Performance optimisation strategies.
- Statistical validation methods.
- Technical documentation.

The development process involved questioning, evaluating, implementing and testing AI-generated suggestions rather than simply accepting a complete generated application.

The [original AI tutoring prompt](AI_PROMPT.md) is included in this repository for transparency and reproducibility. 
I reccomend hand typing the code generated by the prompt rather than copying and pasting to optimize the learning experince. The final design differed from the prompted design do to the interitive design process I utilized during development. 

## Technologies and Skills

**Technologies:** Godot 4.7, GDScript, Git, GitHub

**Technical concepts:** Procedural generation, Gaussian randomness, vector mathematics, coordinate transformations, texture manipulation, numerical simulation, modular software architecture and event-driven UI.

**Development practices:** Iterative prototyping, requirements analysis, technical problem-solving, statistical validation, performance optimisation and AI-assisted software development.
