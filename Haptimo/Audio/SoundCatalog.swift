import Foundation

// MARK: - Synthesis Types

/// Synthesis model used for a given variation.
/// Each case corresponds to a distinct generator implemented by SoundPlayer voices.
enum SynthesisType {
    /// Single sine with quick attack + exponential pitch/amplitude decay.
    /// The "body" of a water droplet landing on a surface.
    case dropletBody
    /// Short burst of filtered noise — the surface detail that coincides with a droplet impact.
    case surfaceSplash
    /// Very quick high-frequency blip that trails a droplet — adds perceived "wetness".
    case dropletTail
    /// Gentle smoothed noise bed — underlying water ambience for hold.
    case softBed
    /// Low-frequency slow LFO tone — felt-more-than-heard pulse beneath a bed.
    case slowPulse
    /// Soft ripple sustain — gently modulated low-pass noise for swipe base layer.
    case rippleSoft
    /// Textured ripple — brighter filtered noise for velocity-driven swipe layer.
    case rippleTexture
    /// Quieter starter drop used at swipe/hold onset to mask the loop fade-in.
    case starterDrop
}

// MARK: - Sound Categories

/// Semantic category of sounds. One category = one "slot" in a layered mix;
/// multiple variations per category are picked with avoidance of recent repeats.
enum SoundCategory: String, Hashable {
    // Water - tap layers
    case waterTapDrop          // core droplet body
    case waterTapSurface       // surface splash detail
    case waterTapTail          // subtle high-freq tail after drop

    // Water - swipe layers
    case waterSwipeSoft        // base continuous soft ripple
    case waterSwipeTexture     // velocity-dependent texture layer
    case waterSwipeStarter     // one-shot onset at swipe start

    // Water - hold layers
    case waterHoldBed          // quiet continuous bed
    case waterHoldPulse        // very slow LFO over bed
    case waterHoldStart        // one-shot onset at hold start

    // Placeholders for future Bubble/Pulse categories. They remain empty in
    // SoundCatalog for now, but having them listed preserves the shape of the
    // category space so Phase 5 migration is a drop-in population.
    case bubbleTapBody
    case bubbleHoldLoop
    case bubbleSwipeLoop
    case pulseTapBody
    case pulseHoldLoop
    case pulseSwipeLoop
}

// MARK: - SoundVariation

/// Immutable parameter set describing exactly how to synthesize one voice.
/// Variations are rendered by SoundPlayer using the `synthesis` type as a dispatch key.
struct SoundVariation {
    let id: String
    let synthesis: SynthesisType

    // Pitch envelope: f(t) = endFreq + (startFreq - endFreq) * exp(-t * pitchDecayRate)
    let startFreq: Float
    let endFreq: Float
    let pitchDecayRate: Float     // 1/sec, 0 = no pitch change

    // Amplitude envelope (simplified ADSR-ish shape)
    let attackTime: Float         // sec — fade from 0 to peakGain
    let decayTime: Float          // sec — fade from peakGain to sustainLevel (one-shots collapse this to release)
    let sustainLevel: Float       // 0...1 (as fraction of peakGain)
    let releaseTime: Float        // sec — fade from sustain to 0 (loop fade-out uses this as fallback)
    let peakGain: Float           // 0...1 linear

    // Tonal shaping
    let lowpassCutoffHz: Float    // Hz (0 = no filter)
    let noiseMix: Float           // 0...1 — how much noise vs tonal content
    let brightness: Float         // 0...1 — overall high-shelf tilt (used by SoundPlayer tone stage)

    // Modulation (LFO on pitch or amplitude depending on synthesis type)
    let modulationRateHz: Float   // LFO rate
    let modulationDepth: Float    // 0...1

    // Scheduling
    let nominalDuration: Float    // sec — expected duration for one-shots; 0 for loops
    let isLoop: Bool
}

// MARK: - SoundCatalog

/// Catalog of all sound variations, organized by SoundCategory.
/// This is the single source of truth for "what does category X actually sound like".
/// Multiple variations per category enables per-playback randomization so consecutive
/// sounds never feel like identical copies.
enum SoundCatalog {

    static let variations: [SoundCategory: [SoundVariation]] = [

        // MARK: - Water tap (layered: drop + surface + tail)

        .waterTapDrop: [
            // v1 — warm mid drop, the "reference" water tap
            SoundVariation(
                id: "water.tap.drop.v1",
                synthesis: .dropletBody,
                startFreq: 820, endFreq: 260, pitchDecayRate: 28,
                attackTime: 0.003, decayTime: 0.18, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.42,
                lowpassCutoffHz: 4200, noiseMix: 0.05, brightness: 0.55,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.22, isLoop: false
            ),
            // v2 — brighter higher droplet
            SoundVariation(
                id: "water.tap.drop.v2",
                synthesis: .dropletBody,
                startFreq: 980, endFreq: 300, pitchDecayRate: 34,
                attackTime: 0.002, decayTime: 0.16, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.40,
                lowpassCutoffHz: 4600, noiseMix: 0.04, brightness: 0.62,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.20, isLoop: false
            ),
            // v3 — darker larger drop
            SoundVariation(
                id: "water.tap.drop.v3",
                synthesis: .dropletBody,
                startFreq: 680, endFreq: 200, pitchDecayRate: 22,
                attackTime: 0.004, decayTime: 0.22, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.44,
                lowpassCutoffHz: 3600, noiseMix: 0.07, brightness: 0.48,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.26, isLoop: false
            ),
            // v4 — tiny fast droplet
            SoundVariation(
                id: "water.tap.drop.v4",
                synthesis: .dropletBody,
                startFreq: 1100, endFreq: 340, pitchDecayRate: 42,
                attackTime: 0.002, decayTime: 0.13, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.36,
                lowpassCutoffHz: 4800, noiseMix: 0.04, brightness: 0.68,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.16, isLoop: false
            ),
            // v5 — deep slow drop
            SoundVariation(
                id: "water.tap.drop.v5",
                synthesis: .dropletBody,
                startFreq: 560, endFreq: 170, pitchDecayRate: 18,
                attackTime: 0.005, decayTime: 0.26, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.46,
                lowpassCutoffHz: 3000, noiseMix: 0.08, brightness: 0.42,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.32, isLoop: false
            ),
            // v6 — midweight balanced
            SoundVariation(
                id: "water.tap.drop.v6",
                synthesis: .dropletBody,
                startFreq: 760, endFreq: 240, pitchDecayRate: 30,
                attackTime: 0.003, decayTime: 0.19, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.41,
                lowpassCutoffHz: 4000, noiseMix: 0.05, brightness: 0.52,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.23, isLoop: false
            ),
        ],

        .waterTapSurface: [
            // v1 — short wet splash
            SoundVariation(
                id: "water.tap.surface.v1",
                synthesis: .surfaceSplash,
                startFreq: 2400, endFreq: 1200, pitchDecayRate: 60,
                attackTime: 0.001, decayTime: 0.05, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.12,
                lowpassCutoffHz: 3800, noiseMix: 0.85, brightness: 0.75,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.07, isLoop: false
            ),
            // v2 — brighter splash
            SoundVariation(
                id: "water.tap.surface.v2",
                synthesis: .surfaceSplash,
                startFreq: 2800, endFreq: 1400, pitchDecayRate: 70,
                attackTime: 0.001, decayTime: 0.04, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.10,
                lowpassCutoffHz: 4200, noiseMix: 0.90, brightness: 0.82,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.06, isLoop: false
            ),
            // v3 — softer wet
            SoundVariation(
                id: "water.tap.surface.v3",
                synthesis: .surfaceSplash,
                startFreq: 2100, endFreq: 900, pitchDecayRate: 55,
                attackTime: 0.002, decayTime: 0.06, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.11,
                lowpassCutoffHz: 3400, noiseMix: 0.78, brightness: 0.68,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.08, isLoop: false
            ),
        ],

        .waterTapTail: [
            // v1 — high plink
            SoundVariation(
                id: "water.tap.tail.v1",
                synthesis: .dropletTail,
                startFreq: 2600, endFreq: 2200, pitchDecayRate: 24,
                attackTime: 0.004, decayTime: 0.12, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.08,
                lowpassCutoffHz: 5000, noiseMix: 0.0, brightness: 0.70,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.14, isLoop: false
            ),
            // v2 — softer plink
            SoundVariation(
                id: "water.tap.tail.v2",
                synthesis: .dropletTail,
                startFreq: 2200, endFreq: 1800, pitchDecayRate: 20,
                attackTime: 0.005, decayTime: 0.14, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.07,
                lowpassCutoffHz: 4600, noiseMix: 0.0, brightness: 0.60,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.16, isLoop: false
            ),
        ],

        // MARK: - Water swipe (layered loops)

        .waterSwipeSoft: [
            SoundVariation(
                id: "water.swipe.soft.v1",
                synthesis: .rippleSoft,
                startFreq: 420, endFreq: 420, pitchDecayRate: 0,
                attackTime: 0.08, decayTime: 0, sustainLevel: 1.0, releaseTime: 0.20,
                peakGain: 0.18,
                lowpassCutoffHz: 1400, noiseMix: 0.55, brightness: 0.32,
                modulationRateHz: 0.8, modulationDepth: 0.08,
                nominalDuration: 0, isLoop: true
            ),
            SoundVariation(
                id: "water.swipe.soft.v2",
                synthesis: .rippleSoft,
                startFreq: 380, endFreq: 380, pitchDecayRate: 0,
                attackTime: 0.09, decayTime: 0, sustainLevel: 1.0, releaseTime: 0.22,
                peakGain: 0.17,
                lowpassCutoffHz: 1300, noiseMix: 0.60, brightness: 0.30,
                modulationRateHz: 0.6, modulationDepth: 0.09,
                nominalDuration: 0, isLoop: true
            ),
        ],

        .waterSwipeTexture: [
            SoundVariation(
                id: "water.swipe.texture.v1",
                synthesis: .rippleTexture,
                startFreq: 900, endFreq: 900, pitchDecayRate: 0,
                attackTime: 0.06, decayTime: 0, sustainLevel: 1.0, releaseTime: 0.18,
                peakGain: 0.14,
                lowpassCutoffHz: 3000, noiseMix: 0.72, brightness: 0.56,
                modulationRateHz: 1.3, modulationDepth: 0.12,
                nominalDuration: 0, isLoop: true
            ),
            SoundVariation(
                id: "water.swipe.texture.v2",
                synthesis: .rippleTexture,
                startFreq: 780, endFreq: 780, pitchDecayRate: 0,
                attackTime: 0.06, decayTime: 0, sustainLevel: 1.0, releaseTime: 0.18,
                peakGain: 0.13,
                lowpassCutoffHz: 2700, noiseMix: 0.78, brightness: 0.50,
                modulationRateHz: 1.1, modulationDepth: 0.10,
                nominalDuration: 0, isLoop: true
            ),
        ],

        .waterSwipeStarter: [
            // Reduced-gain droplet used to mask loop fade-in at swipe onset.
            SoundVariation(
                id: "water.swipe.starter.v1",
                synthesis: .starterDrop,
                startFreq: 700, endFreq: 240, pitchDecayRate: 26,
                attackTime: 0.003, decayTime: 0.18, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.22,
                lowpassCutoffHz: 3600, noiseMix: 0.10, brightness: 0.45,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.22, isLoop: false
            ),
        ],

        // MARK: - Water hold (bed + pulse + onset)

        .waterHoldBed: [
            SoundVariation(
                id: "water.hold.bed.v1",
                synthesis: .softBed,
                startFreq: 280, endFreq: 280, pitchDecayRate: 0,
                attackTime: 0.35, decayTime: 0, sustainLevel: 1.0, releaseTime: 0.55,
                peakGain: 0.12,
                lowpassCutoffHz: 900, noiseMix: 0.78, brightness: 0.22,
                modulationRateHz: 0.25, modulationDepth: 0.06,
                nominalDuration: 0, isLoop: true
            ),
        ],

        .waterHoldPulse: [
            SoundVariation(
                id: "water.hold.pulse.v1",
                synthesis: .slowPulse,
                startFreq: 90, endFreq: 90, pitchDecayRate: 0,
                attackTime: 0.60, decayTime: 0, sustainLevel: 1.0, releaseTime: 0.80,
                peakGain: 0.08,
                lowpassCutoffHz: 200, noiseMix: 0.0, brightness: 0.0,
                modulationRateHz: 0.30, modulationDepth: 0.40,
                nominalDuration: 0, isLoop: true
            ),
        ],

        .waterHoldStart: [
            SoundVariation(
                id: "water.hold.start.v1",
                synthesis: .starterDrop,
                startFreq: 620, endFreq: 220, pitchDecayRate: 24,
                attackTime: 0.004, decayTime: 0.22, sustainLevel: 0, releaseTime: 0,
                peakGain: 0.20,
                lowpassCutoffHz: 3200, noiseMix: 0.12, brightness: 0.42,
                modulationRateHz: 0, modulationDepth: 0,
                nominalDuration: 0.26, isLoop: false
            ),
        ],

        // MARK: - Placeholders for future migration (Phase 5)

        .bubbleTapBody: [],
        .bubbleHoldLoop: [],
        .bubbleSwipeLoop: [],
        .pulseTapBody: [],
        .pulseHoldLoop: [],
        .pulseSwipeLoop: [],
    ]

    /// All variations registered for the given category (possibly empty).
    static func all(for category: SoundCategory) -> [SoundVariation] {
        variations[category] ?? []
    }

    /// Whether the catalog has at least one variation for this category.
    static func isPopulated(_ category: SoundCategory) -> Bool {
        !(variations[category]?.isEmpty ?? true)
    }
}
