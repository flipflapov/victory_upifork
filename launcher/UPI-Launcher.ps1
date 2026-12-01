# UPI Launcher: starts the title with this fork's settings for an NVIDIA card
# of 12 GB and a PC of 16 GB of RAM. Setup.cmd installs it beside victory.exe
# in %LOCALAPPDATA%\UPI Launcher; its shortcuts pass -Turbo, -SeriesX or -Safe.
#   (none)    Series S, codec-d/cool_fox's profile as its launcher runs Series
#             S, the GTX 1660 settings: the title's own lower settings and
#             about 7.6 GB of title memory instead of 13.5
#   -Turbo    the same with renderer ports of avatarmanz/VIctory-7900XTX:
#             1 (the title's graphics heap in place: faces are drawn with
#             it), 2 (its descriptor stores mark their slots) and 6 (the
#             write guards' lock shared), and 2 GB of buffer copies in the
#             card's memory instead of 1. Port 7 is left out: on 6 cores its
#             heaps' records kept the submitting thread waiting ~40 ms a
#             frame (run 2026-11-26 19:02); port 5 too: it translates every
#             shader again and was measured on AMD only. Also the title's
#             committed graphics memory used in place (VICTORY_INPLACE=1):
#             its windows were 3.1-3.6 GB of copies in the PC's 16 GB.
#   -SeriesX  the Series X profile, without the ports (13.5 GB of title
#             memory: slow on a PC of 16 GB, it pages)
#   -Safe     Series S without the newest threading
#             (the first thing to try when something is wrong)
#   -Diag     the diagnostics build (Setup.cmd -Diag makes it): a timeline
#             of 3 frames at 4 and at 5.5 minutes (logs\timeline-*.json and
#             .txt: the chain of work and waits each frame came out of) and
#             the memory lines by category
#   -Plain    with -Turbo: the accelerations that run while the title plays
#             and may show it stale bytes off (indirect records clamped one
#             at a time, the title's own fills and placed copies waited for,
#             write-combined memory copied back, no memory used in place):
#             to tell whether a fault of the picture comes from them
#   -Light    a lighter set of the title's own graphics settings written
#             into them (shorter detail and grass distances and the rest;
#             without it the file the title wrote first is put back)
#   -NoPrep   leaves the PC as it is (by default, while the game runs: the
#             high performance power plan, Game DVR off, and programs in the
#             background at below normal CPU and low memory priority with
#             their RAM handed back; all undone when the game ends; after
#             neptune-turbo.ps1 of Dolberthi/neptune-dolberth-nvidia-8gb)
# A VICTORY_* variable set before this script runs wins over its setting.
# Keep this file ASCII: Windows PowerShell 5.1 reads a script without a byte
# order mark in the system code page.
param([switch]$Turbo, [switch]$SeriesX, [switch]$Safe, [switch]$NoPrep, [switch]$Diag, [switch]$Light, [switch]$Plain)
$ErrorActionPreference = 'Stop'

$here = $PSScriptRoot
$runtime = Join-Path $here $(if ($Diag) { 'victory-diag.exe' } else { 'victory.exe' })
$config = Join-Path $here 'game-path.txt'
if (!(Test-Path -LiteralPath $runtime -PathType Leaf) -or !(Test-Path -LiteralPath $config -PathType Leaf)) {
    Write-Host "victory.exe or game-path.txt is missing in $here. Run Setup.cmd again."
    Read-Host 'Press Enter to close' | Out-Null
    exit 2
}
$game = ([IO.File]::ReadAllText($config)).Trim()
if (!(Test-Path -LiteralPath $game -PathType Leaf)) {
    Write-Host "The game executable is not where Setup saw it: $game. Run Setup.cmd again."
    Read-Host 'Press Enter to close' | Out-Null
    exit 2
}

# codec-d/cool_fox's launcher profile ("pareto-residency", RTX-tested), the
# settings that took a GTX 1660 6 GB from ~280 to ~100 ms a frame
# (Impre-visible/victory-gtx1660), sized for 12 GB here, and caps for 16 GB.
$settings = [ordered]@{
    # cool_fox profile
    VICTORY_TEXTURE_NO_WAIT     = '1'
    VICTORY_RELAY               = '2'
    VICTORY_RELAY_COPY          = '1'
    VICTORY_WIDE_BACK           = '1'
    VICTORY_CARD_REHASH_RUNS    = '1'
    VICTORY_JOIN_COPIES         = '1'
    VICTORY_INDIRECT_WINDOW     = '1'
    VICTORY_INDIRECT_BATCH      = '2'
    VICTORY_CARD_STEPS          = '2'
    VICTORY_MAP_THREADS         = '1'
    VICTORY_CARD_AWAKE          = '1'
    VICTORY_SHOW_AFTER          = '1'
    VICTORY_AMBIENT             = '0.8'
    VICTORY_AMBIENT_AIR         = '1.5'
    VICTORY_THIN                = '1'
    VICTORY_JOIN_PARTS          = '8'
    VICTORY_UPLOAD_AHEAD        = '1'
    VICTORY_CARD_BUFFERS_MIN_KB = '64'
    # victory-gtx1660: buffer copies in the card's memory instead of the
    # PC's, and what shaders read of memory windows (1536 MB: its advice for
    # 8 GB or more; the CPU's side of a window stays in the PC's memory),
    # texture copies started a level down
    # (2; 3 is softer and saved no time here: textures cost ~1 ms a frame),
    # textures not made level by level
    VICTORY_CARD_BUFFERS_MB     = '1024'
    VICTORY_CARD_WINDOWS_MB     = '1536'
    VICTORY_TEXTURE_MIP_DROP    = '2'
    VICTORY_LEVELS_ON_DEMAND    = '0'
    # 16 GB of RAM: loose copies of title windows capped while RAM is short
    VICTORY_WINDOW_BUDGET_MB    = '1024'
    # every ray a miss while the ray-tracing structure builder is off (after
    # edsuuu/VI-BR-PORT 7d7b9e49 and the passes after it): the ray-only
    # passes are left out, lights reach what they face (faces were black in
    # cutscenes). Part of the shader translation: set in every mode, or each
    # change of mode would translate every shader again.
    VICTORY_RT_MISS             = '1'
    # the title's output at 1920x1080 (the screen here), not 3840x2160: it
    # renders at 2/3 of its output, so 1280x720 instead of 2560x1440, four
    # times fewer pixels, and its 4K picture was scaled down to the window
    # anyway (run 2026-11-28 00:42: one water draw 31-41 ms of the card, the
    # card 130-160 ms a frame). As edsuuu/VI-BR-PORT and VIctory-NVIDIA run.
    VICTORY_OUTPUT              = '1920x1080'
    VICTORY_DISPLAY_MODE        = '1920x1080'
    # (The water's tile list, CS_TransmissionVolumetrics_GenerateTiles
    # 1aa247ed3653b616, is not named for the paired form since run 2026-11-30
    # 20:50: with it the water's two indirect draws took 90 ms of the card a
    # frame where they were (451 ms at most; 6 ms before) and a dark block
    # stood in front of the boat. Its appends take a slot a lane instead, in
    # the translator, after crossducking/RAZDA4A-XEN: VICTORY_WATER_TILE_SLOTS.)
    # the title's motion blur left out by its first pass (CS_MotionBlurDownSample,
    # four variants), so the later passes find no movement and blur nothing: it
    # blurs by one frame's movement, so at 10 frames a second its smears are three
    # times as long as at the console's 30 and break into blocks of an older
    # picture on camera turns (ProjectLeonida/mandy 504ea0e41, voidopcode/vilocity
    # a0aa988). Not part of the shader translation.
    # Also left out, as before 28 Nov: the decal heap's relocations
    # (CS_DefragHeap_ComputeRelocations 02384a60fda6f2d0) and the meshlets'
    # triangles (CS_CollectTriangles_Meshlets 6b82bc7d22016cb5). No form
    # translated them then and they were dropped; the paired form's last try
    # has run them since 28 Nov, and white blocks (on glass indoors) and
    # trees shown and gone again came after. ProjectLeonida/mandy saw white
    # blotches from the heap's relocations in 32-lane halves. And the heat
    # haze's in-scattering (731a39171b568298), which furrVIco's launcher
    # leaves out by default ("slower and can smear").
    VICTORY_LEAVE_OUT           = '51e19585b4753814,aaabcd7a8ec90db8,9f3ecb8d133084bf,2a00e6082220d9a5,02384a60fda6f2d0,6b82bc7d22016cb5,731a39171b568298'
    # (Not VICTORY_WAVE_PAIRED=early, the paired form before the forms with
    # group barriers for every program, after VIctory-NVIDIA 05d1c5641: in run
    # 2026-12-01 00:14 white blocky haze covered much of the picture and the
    # trees flickered all the same.)
    # Shaders saved as the title gives them and as translated, into
    # shaders-water beside the launcher, to be looked at: the distant windows'
    # lights (their two draws took 25-265 ms of the card a frame where the
    # city is in view across water, runs of 2026-11-30) and what picks their
    # windows, and the trees' and plants' programs (shown and gone again).
    # the glass prepass (PS_AlphaPrepass d16aa6328e7f5025) tests depth before it
    # runs, as on the console: with the late test it wrote the glass's depth
    # and motion over what stands in front of the pane (edsuuu/VI-BR-PORT
    # b5d12f26, 34ceddaa; given to every program that asks, the picture broke
    # there, so it is named). Only this program's cache entry changes.
    VICTORY_EARLY_DEPTH_FOR     = 'd16aa6328e7f5025'
    # The title's instance culling passes (CS_*_BatchCull_c47eb2b0: trees and
    # their impostors, props, props without a cull, the simple ones, the
    # SLODs) in the paired form: one 32-lane host wave runs a whole console
    # wave of 64. They append the instances they keep with the allocation idiom
    # (a bit count, an atomic add by one lane, v_mbcnt) inside lane branches
    # and keep the 64-bit lane mask as data; the four tree passes took the
    # local-waves form, each half wave on its own (offline, the containers of
    # run 2026-11-30), as the water's tile list did when whole tiles of open
    # water stayed dark (edsuuu/VI-BR-PORT cf3394b6). In that form trees and
    # some objects were drawn a frame and gone the next in every mode (runs of
    # 1 Dec, turbo and safe; VIctory-NVIDIA 05d1c5641 saw the same and ended
    # it with its folded form). The grass pass translates in the first form
    # and is not named. Only these programs' cache entries change.
    # The game's own quality settings in its code, byte-checked against
    # 1.0.2.1 and left alone on any other build (ToLIManl/VIctory-Hydra's
    # engine knobs, its Play-VIctory.cmd set): world LOD at 0.25 (287 m; the
    # Series S stock 0.50), small far objects culled from 4.5, vehicle LOD
    # bias 1.5, shadow maps 1024 px, volumetrics 128 px and tier 0, trees at
    # medium without tessellation, no grass or alpha-tinted shadows, low
    # tessellation. On an RTX 3060 with a Ryzen 5 5600X it took draws from
    # 4,069 to 2,369 a frame and the median from 17.4 to 21.7 fps; here each
    # draw costs the threads that translate lists ~87 us (run 2026-12-01).
    VICTORY_LOD_SCALE           = '0.25'
    VICTORY_SMALL_CULL          = '4.5'
    VICTORY_VEHICLE_LOD_BIAS    = '1.5'
    VICTORY_LOW_SHADOWS         = '1024'
    VICTORY_LOW_VOLUMETRIC      = '1'
    VICTORY_VOLUMETRIC_QUALITY  = '0'
    VICTORY_TREE_TESS           = '0'
    VICTORY_TREE_QUALITY        = 'med'
    VICTORY_GRASS_SHADOWS       = '0'
    VICTORY_SHADOW_EXTRAS       = '0'
    VICTORY_TESS_LOW            = '1'
    # The paired form's programs (the culling passes, above): from the
    # containers of run 2026-12-02 00:06 (offline, 66 programs of the
    # visibility chain) the four tree passes and the props' pass took local
    # waves; CS_Visibility (369cbe906ea72764) the wave-wide branches, the
    # form VIctory-NVIDIA 05d1c5641 still saw foliage flicker in, and
    # CS_DrawBatch (f8f50ab85e7b10bb) the form without skips: both translate
    # paired and are named. The simple and SLOD passes, the grass pass and the
    # depth pyramid translate in the first form and are not.
    VICTORY_WAVE_PAIRED_FOR     = '55679a0547649d0b,7c9a6a83826cdfac,21f7ad7863620328,89d08e561897d4e5,17af15c4015cb4b6,fdd56d97a806bcca,369cbe906ea72764,f8f50ab85e7b10bb'
    VICTORY_SHADER_SAVE_NAMES   = 'DistantWindow,DistantLight,Tree,Foliage,Grass,Plant,Imposter,BatchCull,DepthPyramid,Visibility,PackInstances,LodBlend,DrawBatch,BatchReadback,CullMask,CulledMeshlet,AllocBatch,InstanceRotation'
    # the frame statistics line (fps, ms/frame) and the memory lines in the
    # log (VICTORY_BLOBS_LOG=1 adds the shaders that do not translate and
    # what the pipeline methods 0x1c8 and 0x218 are given, as base64)
    VICTORY_LOG                 = 'info'
}
if ($Safe) {
    foreach ($k in 'VICTORY_THIN', 'VICTORY_JOIN_PARTS', 'VICTORY_UPLOAD_AHEAD') {
        $settings.Remove($k)
    }
    # The safe mode keeps each host list's own command allocator and leaves
    # freed physical pages as they were (both new on 1 Dec, after
    # bymsec/victory-rx580), to tell a fault of theirs from another.
    $settings['VICTORY_ALLOCATOR_POOL'] = '0'
    $settings['VICTORY_FREE_RESET'] = '0'
}
if ($Turbo -and !$Safe) {
    # avatarmanz/VIctory-7900XTX renderer ports (byte-checked against this
    # executable; 45 ms a frame on Series S there with 5 and 7 as well).
    # Not port 1 (VICTORY_PORT_CONSTANTS=1) since run 2026-11-27 23:11: the
    # title's 185 MB constant heap read in place is read by the card across
    # the bus (PCIe 3.0 here) by nearly every draw: the card took 90-160 ms a
    # frame spread over ~1,000 of the title's pipelines. edsuuu/VI-BR-PORT
    # measured its copy in the card's memory faster on NVIDIA (23.0 -> 25.4
    # and 23.8 -> 27.7 fps). The faces it brought here are now every ray a
    # miss's (VICTORY_RT_MISS) and the bake's programs known by name.
    # Not port 2 (VICTORY_PORT_DESCRIPTORS=1) since 1 Dec: six patched stores
    # of the title's tell it of the descriptor records written, but the
    # title writes others from at least four more places of its own and two
    # outside it, which only its fallback finds, 16 pages a frame: some 80
    # records a frame showed an earlier view until then (run 2026-12-01
    # 14:42, 6,856 such lines; objects with wrong textures or none). With it
    # the heaps' records took 6.7-25 ms a frame; without it, in the safe
    # mode's run of the same day, every changed page (~45 a frame) was read
    # in 3.1-3.5 ms.
    $settings['VICTORY_PORT_GUARD'] = '1'
    # buffer copies in the card's memory, not the PC's 16 GB (they stop
    # going there while less than a fifth of the card's budget is free)
    $settings['VICTORY_CARD_BUFFERS_MB'] = '2048'
    # windows of the title's committed graphics memory (its vertex, index
    # and constant pools, ~3.9 GB) read by the card where the title has
    # them: no copy, no refresh, nothing sent up (stage 1 of crate::inplace;
    # their pages stay in RAM while in place, at most 4 GB)
    $settings['VICTORY_INPLACE'] = '1'
    # (Not VICTORY_WINDOW_KB=1024 with VICTORY_WINDOW_TAILS=1, Neptune's 16 GB
    # profile: in run 2026-11-26 22:58 the windows went from 628 to 2,000-3,000
    # and their copies from 2.6-3.2 to 4.5-5 GB, the same memory standing in
    # several windows, and the card's share of the PC's memory overflowed.)
    # Windows of title memory in the card's own memory, filled by the CPU
    # through the bus, with no copy in the PC's memory, where the PC and the
    # driver offer it (a resizable BAR); else as before. They stop going
    # there at 80 % of the card's budget.
    $settings['VICTORY_WINDOWS_BAR_MB'] = '2048'
    # A queue's wait for a fence counts as met once the line has given the
    # card its signal (the title's queues all go to the host's one queue, in
    # order), not only once the card ran it and the relay landed it: run
    # 2026-11-27 00:00 had every party waiting for another, the card half
    # busy and the title 330 ms a frame at presents.
    $settings['VICTORY_GPU_ORDERED_WAITS'] = '1'
    # Memory, from DoubleGhosty/cool_fox (Esteban Viera's switches): idle host
    # lists none took let go after 10 s (a D3D12 allocator keeps the most its
    # commands ever took; ~1,500 lists stand here), and at most 256 MB of send
    # buffers kept spare instead of 768 (they count against the card's share
    # of the PC's memory, 7.5 GB here)
    $settings['VICTORY_LIST_IDLE_TRIM_S'] = '10'
    # (64 since run 2026-11-27 23:11: the card's share of the PC's memory ran
    # out as the heist began, 7.6 of 7.5 GB)
    $settings['VICTORY_SEND_SPARE_MB'] = '64'
    # what changed on the CPU's side of copies in the card's memory goes up
    # on a copy queue of its own while the card still draws (run 2026-11-27
    # 22:25: the drawing queue spent 22-50 ms a frame bringing those copies
    # up to date, ~50 MB a frame across the bus, doing nothing else)
    $settings['VICTORY_UP_QUEUE'] = '1'
    # the CPU's sides of copies in the card's memory in plain memory of ours,
    # which can be paged out, not in buffers the card could read (it never
    # reads them with the sends from each submission's own memory): run
    # 2026-11-27 23:50 had 2.4 GB of them in the card's share of the PC's
    # memory, which ran out as the heist began (7.7 of 7.5 GB)
    $settings['VICTORY_CARD_PLAIN'] = '1'
    # (Not VICTORY_WATER_LIGHT=0: run 2026-11-28 02:12 had half of the water
    # black without the water's tiled light; it runs, flicker and all.)
    # Tuning of crossducking/RAZDA4A-XEN's presets, made on a 6-core PC with
    # 16 GB (each switch is this build's own, see its doc comment):
    # the pass that uploads textures picked by index within 8 ms a frame,
    # not 250, and without the backlog's triple budget (it took 14-45 ms a
    # frame of the submitting thread in run 02:12); presents two in the line
    # (a present waited 34-47 ms for the one before it to be sent); barrier
    # calls joined; the wide helpers kept awake 100 us; pieces an earlier
    # fetch holds left out; a placed copy refuses a submission only where
    # it stands behind what the card does in front; 16 parts joined;
    # 6 threads translating lists, not 8 (the 6 cores have the title's
    # threads, the submitting one and three landing ones too); the write
    # watch asked on several threads.
    $settings['VICTORY_TEXTURE_STAGE_MS'] = '8'
    $settings['VICTORY_TEXTURE_CATCHUP'] = '0'
    $settings['VICTORY_SUBMIT_FRAMES'] = '2'
    $settings['VICTORY_JOIN_BARRIERS'] = '1'
    $settings['VICTORY_WIDE_SPIN'] = '100'
    $settings['VICTORY_LAND_SKIP'] = '1'
    $settings['VICTORY_PLACED_ORDER'] = '1'
    $settings['VICTORY_JOIN_PARTS'] = '16'
    $settings['VICTORY_THIN_THREADS'] = '6'
    $settings['VICTORY_ASK_SPREAD'] = '1'
    # what shaders write into title memory the title asked for as
    # write-combined (which the console's CPU writes, not reads) stays on the
    # card, not copied back (crossducking/RAZDA4A-XEN: copy-back 27 -> 0.5 MB
    # a frame on a 6-core PC with 16 GB; here 28-37 MB and 33-49 ms a frame)
    $settings['VICTORY_WC_NO_BACK'] = '1'
    # frames shown as soon as presented, not at the screen's next refresh
    # (DXGI tearing, trustno1-coder/VIctory-NVIDIA: about 2 fps more there);
    # a present the driver refuses that way falls back for the rest of the
    # run. Without G-SYNC or FreeSync a frame may tear.
    $settings['VICTORY_TEARING'] = '1'
    # The submitting thread waited 48 ms a frame for every flight to land (run
    # 2026-11-28 10:00: "title memory read by a fill of upload memory"): the
    # title copies a few hundred bytes of constants a frame into its ring, in
    # the heap the skinning passes declare written as a whole, and fills a
    # constant buffer from them. A small fill or copy at its place into bytes no
    # shader wrote lately (or no flight declares) is the title's own and waits
    # for nothing (ProjectLeonida/mandy: 88.5 -> 73.9 ms a frame; mean 116.8 ->
    # 104.9 ms with the fill rule alone).
    $settings['VICTORY_FILL_TITLE'] = '1'
    # Back on since run 2026-11-30 21:24, which ran without it: the submitting
    # thread waited 43 ms a frame on average for flights for "what a copy at
    # its place writes" (the title's ring of constants), against 8 with it in
    # the run before (which had 19 more for title memory changed under shader
    # writes; 4 in the run without). (Not VICTORY_STORE_BESIDE=1: the run with
    # both had that wait, which may be its.)
    $settings['VICTORY_PLACED_TITLE'] = '1'
    # The card is busy most of the frame here: a loop of ours keeping its
    # clocks up only takes its share (mandy measured +2 ms a frame with it on
    # a busy card).
    $settings['VICTORY_CARD_AWAKE'] = '0'
    # As edsuuu/VI-BR-PORT's play.ps1, whose Series S profile measured 27-30
    # fps (RTX 4060 Ti, i7-13700K, 64 GB): the title's own upscaler, not
    # FidelityFX (the same 2/3 scale inside, without FidelityFX's passes on
    # the card); and the copies in the card's memory whose CPU side changed
    # taken from a list, not looked for among ~3,700 thirty times a frame (5%
    # of the submitting thread there).
    $settings['VICTORY_UPSCALER'] = '6'
    $settings['VICTORY_CARD_TOUCHED'] = '1'
    # The title's physical pages in sections of 16 MiB, not one section of
    # 6.1 GiB: the host walks a section's views (hundreds of thousands)
    # under its lock for each page it moves, and every map and unmap of the
    # title's waits for it. ProjectLeonida/mandy (6 cores, walking): title
    # memory held for mapping changes 43 -> 9 ms a frame, the frame 111.6 ->
    # 94.4 ms on average (after Op-lite/OP-lite, vilocity, VIctory-NVIDIA).
    $settings['VICTORY_SECTION_MB'] = '16'
    # Upload and shared buffers of up to 4 MiB cut from 64 MiB blocks made
    # resident once, not each a committed buffer with MakeResident and a wait
    # for the card (ProjectLeonida/mandy, after VIctory-NVIDIA): in run
    # 2026-12-01 02:28 the PC made 30-490 shared buffers a frame where the city
    # loads, 20-1320 ms of the threads a frame, and waited 134 s in all for
    # new memory in a run of 9.5 minutes.
    $settings['VICTORY_SMALL_BUFFER_POOL'] = '1'
    # A thread remembers which window of title memory outside buffers an
    # address was found in while neither table changed (ProjectLeonida/mandy,
    # after gmanka/victory: about 14 ms a frame on a discrete card). (Not
    # bymsec/victory-rx580's 512 KiB windows with tails, 3.04 -> 1.86 GB of
    # windows there: here the finer grid made 2,000-3,000 windows of 628 and
    # 4.5-5 GB of copies of 2.6-3.2, run 2026-11-26 22:58, see above.)
    $settings['VICTORY_QUICK_FIND_WINDOWS'] = '1'
    # The title's six or seven "highest" job threads below normal: they poll
    # for jobs and took every core of a six-core CPU, and the submitting,
    # relay and list threads the frame waits for ran when the scheduler took
    # pity (bymsec/victory-rx580 bfe525a, i5-9600K: frozen log lines 22 of 32
    # before, none of 300 after; here an i5-10400F, six cores).
    $settings['VICTORY_TITLE_HIGHEST'] = '-1'
    # The sun's shadows off (bymsec/victory-rx580's default, twelve places of
    # the game's code, byte-checked): each of the four cascades drew the
    # casters again, ~9,500-10,500 draws a frame by the house in run
    # 2026-12-01 23:50 with the LOD knobs on; the picture is flatter. The
    # shadow knobs above would patch the same places: they are left out.
    $settings['VICTORY_SUN_SHADOWS'] = '0'
    foreach ($k in 'VICTORY_LOW_SHADOWS', 'VICTORY_GRASS_SHADOWS', 'VICTORY_SHADOW_EXTRAS') {
        $settings.Remove($k)
    }
    # The water's two tiled light programs (CS_TransmissionVolumetrics_Tiled
    # 5dc3b25986622949 and _LocalLights 6f225b641c5b0708) in the paired form,
    # wave-wide otherwise, with group barriers in six branches: one dispatch
    # of 6f225b641c5b0708 took 59-72 ms of the card in run 2026-11-30 21:24,
    # and it left the costliest programs paired.
    # (Not the 44 programs ProjectLeonida/mandy names for its own paired form
    # since run 2026-12-01 00:57: with them trees flickered and white blocks
    # stood on glass indoors; among them are the temporal resolves, the
    # screen-space rays and the depth mip scans, and this paired form is
    # edsuuu/VI-BR-PORT's, not mandy's.)
    $settings['VICTORY_WAVE_PAIRED_FOR'] = $settings['VICTORY_WAVE_PAIRED_FOR'] + ',5dc3b25986622949,6f225b641c5b0708'
    # The distant windows' lights left out (VS/PS_DistantWindowEmissives and
    # ...Deferred): their two indirect draws took 25-265 ms of the card a
    # frame where the city is in view (37-65 on average; runs of 30 Nov and
    # 1 Dec), the costliest of all. Far buildings' windows go unlit at night.
    $settings['VICTORY_LEAVE_OUT'] = $settings['VICTORY_LEAVE_OUT'] + ',81749e9de9a48b7b,a09dcf112c9345a7,5661fc67ffeefd94,b611cae927f41d36'
    # (VICTORY_LAND_THREADS=6 was tried in run 2026-11-26 23:30: the landings
    # took as long as with the default 3, waiting on title memory that pages.)
    # (Neptune by Dolberth's smart copy-back, VICTORY_SMART_COPY_BACK=1, is
    # not set: in run 2026-11-26 22:10 it cut copying back from ~50 to ~7 ms
    # a frame and the frame rate not at all, and faces came out crumpled:
    # passes read what shaders wrote before it came back.)
}
if ($Plain) {
    $settings['VICTORY_INDIRECT_BATCH'] = '1'
    $settings['VICTORY_FILL_TITLE'] = '0'
    $settings['VICTORY_PLACED_TITLE'] = '0'
    $settings['VICTORY_WC_NO_BACK'] = '0'
    $settings['VICTORY_INPLACE'] = '0'
}
foreach ($k in $settings.Keys) {
    if (!(Test-Path "Env:$k")) { Set-Item "Env:$k" $settings[$k] }
}
if (!$env:VICTORY_DATA_DIR) { $env:VICTORY_DATA_DIR = Join-Path $here 'state' }
if (!$env:VICTORY_SHADER_SAVE) { $env:VICTORY_SHADER_SAVE = Join-Path $here 'shaders-water' }
# Turbo: a lighter set of the title's own graphics settings (its settings.xml
# in the data folder, which it rewrites with its console defaults when it exits
# by itself), as ProjectLeonida/mandy writes it (LEONIDA_TITLE_GRAPHICS, from
# Aki-Developer's aki-runtime, where on the Series S profile the card's wait
# went from 50-69 ms a frame to about 10) and furrVIco's low-end preset: the
# ray-traced shadows off (every ray is a miss here, so they only cost: the
# title's raster shadows stand in), screen-space occlusion samples 0, motion
# blur off, particle shadows off, shorter detail and grass distances, no
# high-detail cars, the screen-space and height-map shadows off, no vsync of
# the title's own. Only names already in the file are changed; the first file
# is kept as settings.xml.original. Asked for with -Light since run
# 2026-11-30 22:54: trees and objects were shown and gone again from frame
# to frame in the runs with it (the shorter detail distance moves the
# changes of detail closer), and the draws a frame were no fewer.
if ($Light) {
    $lighter = [ordered]@{
        rtDynamicShadows = 'false'; rtLODLightShadows = 'false'; ssroSampleCount = '0'; motionBlur = 'false'
        shadowParticleShadows = 'false'; grassLod = '0.400000'; lodScale = '0.750000'; vehicleHDCount = '0'
        directionalScreenSpaceShadowQuality = '0.000000'; worldHeightShadowQuality = '0.000000'; vSync = '0'
        treeTessellationEnabled = 'false'; volumetricsRaymarchResolutionUnclamped = 'false'
    }
    Get-ChildItem (Join-Path $env:VICTORY_DATA_DIR '*\storage\settings\settings.xml') -ErrorAction SilentlyContinue | ForEach-Object {
        $file = $_.FullName
        try {
            $text = [IO.File]::ReadAllText($file)
            $new = $text
            foreach ($name in $lighter.Keys) {
                $new = [regex]::Replace($new, "(<$name value=`")[^`"]*(`" */>)", "`${1}$($lighter[$name])`${2}")
            }
            if ($new -ne $text) {
                if (!(Test-Path "$file.original")) { Copy-Item $file "$file.original" }
                [IO.File]::WriteAllText($file, $new, (New-Object Text.UTF8Encoding $false))
                Write-Host "The title's graphics settings: the lighter set written (-Light; the first file is $file.original)."
            }
        } catch { Write-Warning "The title's graphics settings were not changed: $($_.Exception.Message)" }
    }
} else {
    # Without -Light: the file as the title wrote it first, once.
    Get-ChildItem (Join-Path $env:VICTORY_DATA_DIR '*\storage\settings\settings.xml.original') -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            $back = $_.FullName -replace '\.original$', ''
            Copy-Item $_.FullName $back -Force
            Remove-Item $_.FullName
            Write-Host "The title's graphics settings: its own put back ($back)."
        } catch { Write-Warning "The title's graphics settings were not put back: $($_.Exception.Message)" }
    }
}
if (!$env:VICTORY_CACHE_DIR) { $env:VICTORY_CACHE_DIR = Join-Path $here 'cache-coolfox' }
$console = if ($SeriesX) { 'series-x' } else { 'series-s' }
if ($Diag) {
    # Diagnostics: the timeline (Chrome trace and its text summary) and the
    # memory lines by category.
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $env:VICTORY_TIMELINE = '240+330,3,' + (Join-Path (Join-Path $here 'logs') "timeline-$stamp.json")
    $env:VICTORY_MEMORY_CATEGORIES = '1'
}
$mode = @($console)
if ($Turbo -and !$Safe) { $mode += 'turbo' }
if ($Safe) { $mode += 'safe' }
if ($Diag) { $mode += 'diag' }
if ($Plain) { $mode += 'plain' }

# What Windows can commit (RAM and page file): the process commits 19-20 GB
# in the world. With 24 GB in all (a small page file) it had under 1 GB left
# and held texture uploads back (run 2026-11-26 21:17).
$commitGb = 0
try { $commitGb = [math]::Round((Get-CimInstance Win32_OperatingSystem).TotalVirtualMemorySize / 1MB) } catch { }
if ($commitGb -gt 0 -and $commitGb -lt 40) {
    Write-Warning "Windows can commit only $commitGb GB (RAM + page file). Set the page file on C: to 49152 MB: System, About, Advanced system settings, Performance, Advanced, Virtual memory. With less the game slows down and holds textures back."
}

# PC preparation while the game runs (after neptune-turbo.ps1 "Preparar" of
# Dolberthi/neptune-dolberth-nvidia-8gb, GPL-3.0-or-later). On 16 GB the
# game pages: what other programs hold in RAM is what it lacks.
function Start-UpiPrep {
    $ErrorActionPreference = 'Continue'
    if (-not ('UpiPrepNative' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class UpiPrepNative {
    [DllImport("kernel32.dll", SetLastError = true)] static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool SetProcessInformation(IntPtr h, int cls, ref uint info, uint size);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool GetProcessInformation(IntPtr h, int cls, ref uint info, uint size);
    [DllImport("psapi.dll", SetLastError = true)] static extern bool EmptyWorkingSet(IntPtr h);
    const uint SET_INFORMATION = 0x0200, QUERY_LIMITED = 0x1000, SET_QUOTA = 0x0100, QUERY_INFORMATION = 0x0400;
    const int ProcessMemoryPriority = 0;
    public static int GetMemoryPriority(int pid) {
        IntPtr h = OpenProcess(QUERY_LIMITED, false, pid);
        if (h == IntPtr.Zero) return -1;
        try { uint p = 0; return GetProcessInformation(h, ProcessMemoryPriority, ref p, 4) ? (int)p : -1; }
        finally { CloseHandle(h); }
    }
    public static bool SetMemoryPriority(int pid, uint priority) {
        IntPtr h = OpenProcess(SET_INFORMATION, false, pid);
        if (h == IntPtr.Zero) return false;
        try { uint p = priority; return SetProcessInformation(h, ProcessMemoryPriority, ref p, 4); }
        finally { CloseHandle(h); }
    }
    public static bool Trim(int pid) {
        IntPtr h = OpenProcess(SET_QUOTA | QUERY_INFORMATION, false, pid);
        if (h == IntPtr.Zero) return false;
        try { return EmptyWorkingSet(h); }
        finally { CloseHandle(h); }
    }
}
'@
    }
    $state = @{ plan = $null; dvr = @(); procs = @(); trimmed = 0 }
    $freeBefore = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1KB)
    # Power: from Balanced or Power saver to Ultimate or High performance.
    $active = $null
    $line0 = (powercfg /getactivescheme) 2>$null | Select-Object -First 1
    if ($line0 -match '([0-9a-fA-F-]{36})') { $active = $Matches[1].ToLower() }
    $plans = (powercfg /list) 2>$null
    $target = @('e9a42b02-d5df-448d-aa00-03f14749eb61', '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c') | Where-Object { $plans -match $_ } | Select-Object -First 1
    if ($target -and $active -and (@('381b4222-f694-41f0-9685-ff5bb260df2e', 'a1841308-3541-4fab-bc81-f71556f20b4a') -contains $active)) {
        powercfg /setactive $target 2>$null | Out-Null
        $state.plan = $active
    }
    # Game DVR's background recording off.
    foreach ($k in @(@('HKCU:\System\GameConfigStore', 'GameDVR_Enabled'),
            @('HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR', 'AppCaptureEnabled'),
            @('HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR', 'HistoricalCaptureEnabled'))) {
        $v = (Get-ItemProperty -Path $k[0] -Name $k[1] -ErrorAction SilentlyContinue).($k[1])
        if ($v -eq 1) {
            Set-ItemProperty -Path $k[0] -Name $k[1] -Value 0 -ErrorAction SilentlyContinue
            $state.dvr += , $k
        }
    }
    # Programs in the background: CPU below normal, memory priority low,
    # their working sets handed back. The system's, the desktop's, sound,
    # consoles and this launcher are left alone.
    $keep = @('idle', 'system', 'registry', 'smss', 'csrss', 'wininit', 'winlogon', 'services', 'lsass', 'lsaiso',
        'svchost', 'fontdrvhost', 'dwm', 'audiodg', 'explorer', 'sihost', 'ctfmon', 'taskhostw', 'runtimebroker',
        'shellexperiencehost', 'startmenuexperiencehost', 'searchapp', 'searchui', 'searchhost', 'textinputhost',
        'applicationframehost', 'lockapp', 'securityhealthsystray', 'securityhealthservice', 'msmpeng', 'conhost',
        'openconsole', 'windowsterminal', 'powershell', 'pwsh', 'cmd', 'victory', 'nvdisplay.container',
        'nvcontainer', 'wudfhost', 'dllhost', 'wmiprvse', 'spoolsv', 'memcompression')
    $session = (Get-Process -Id $PID).SessionId
    foreach ($p in Get-Process) {
        if ($p.Id -le 4 -or $p.Id -eq $PID -or $p.SessionId -ne $session -or $keep -contains $p.ProcessName.ToLower()) { continue }
        $class = $null
        try { $class = $p.PriorityClass } catch { continue }
        if ($null -eq $class) { continue }
        $mem = [UpiPrepNative]::GetMemoryPriority($p.Id)
        $start = $null
        try { $start = $p.StartTime.Ticks } catch { }
        $changed = $false
        if ($class -eq 'Normal' -or $class -eq 'AboveNormal') {
            try { $p.PriorityClass = 'BelowNormal'; $changed = $true } catch { }
        }
        if ($mem -gt 2 -and [UpiPrepNative]::SetMemoryPriority($p.Id, 2)) { $changed = $true }
        if ($changed) { $state.procs += [pscustomobject]@{ id = $p.Id; name = $p.ProcessName; start = $start; class = "$class"; mem = $mem } }
        if ([UpiPrepNative]::Trim($p.Id)) { $state.trimmed++ }
    }
    $freeAfter = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1KB)
    Write-Host ("PC prepared (-NoPrep: not): power plan {0}, Game DVR {1}, {2} background programs lowered, {3} gave their RAM back; RAM free {4} -> {5} MB" -f `
        $(if ($state.plan) { 'high performance' } else { 'as it was' }), $(if ($state.dvr.Count) { 'off' } else { 'as it was' }), $state.procs.Count, $state.trimmed, $freeBefore, $freeAfter)
    $state
}

# Undoes Start-UpiPrep.
function Stop-UpiPrep($state) {
    $ErrorActionPreference = 'Continue'
    if ($state.plan) { powercfg /setactive $state.plan 2>$null | Out-Null }
    foreach ($k in $state.dvr) { Set-ItemProperty -Path $k[0] -Name $k[1] -Value 1 -ErrorAction SilentlyContinue }
    foreach ($r in $state.procs) {
        $p = Get-Process -Id $r.id -ErrorAction SilentlyContinue
        if (-not $p -or $p.ProcessName -ne $r.name) { continue }
        try { if ($r.start -and $p.StartTime.Ticks -ne $r.start) { continue } } catch { }
        try { if ($p.PriorityClass -eq 'BelowNormal') { $p.PriorityClass = $r.class } } catch { }
        if ($r.mem -ge 1) { [void][UpiPrepNative]::SetMemoryPriority($r.id, [uint32]$r.mem) }
    }
    Write-Host "PC preparation undone."
}

$logs = Join-Path $here 'logs'
[IO.Directory]::CreateDirectory($logs) | Out-Null
$log = Join-Path $logs ('run-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + ($mode -join '-') + '.log')
[IO.File]::WriteAllText((Join-Path $logs 'latest.txt'), $log)
$header = @("Runtime $runtime", "Game $game", "console $console", "mode $($mode -join ', ')", "commit limit $commitGb GB")
$header += Get-ChildItem Env:VICTORY_* | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }
[IO.File]::WriteAllLines($log, [string[]]$header)

Write-Host "Starting the game ($($mode -join ', ')). The first start translates shaders and takes long."
Write-Host "Log: $log"
# Through cmd: the runtime's output goes to the log as it writes it, in one
# file, without PowerShell rewrapping its lines.
$cmd = Join-Path $env:SystemRoot 'System32\cmd.exe'
$line = "/c `"`"$runtime`" run `"$game`" --execute --console $console >> `"$log`" 2>&1`""
$prep = $null
if (!$NoPrep) {
    try { $prep = Start-UpiPrep } catch { Write-Warning "PC preparation skipped: $($_.Exception.Message)" }
}
try {
    $process = Start-Process -FilePath $cmd -ArgumentList $line -WorkingDirectory $here -NoNewWindow -Wait -PassThru
} finally {
    if ($prep) { try { Stop-UpiPrep $prep } catch { Write-Warning "PC preparation not fully undone: $($_.Exception.Message)" } }
}
Write-Host "The game ended (exit code $($process.ExitCode)). Log: $log"
if ($process.ExitCode -ne 0) {
    Read-Host 'Press Enter to close' | Out-Null
}
