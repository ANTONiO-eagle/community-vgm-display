# Community VGM F7 0.3 — reviewer entry point

This independent, unofficial Flipper Zero F7 host adds **Save to microSD** and **Sync RGB LEDs** to the existing manual RGB, inversion and bezel controls. It uses the unchanged **VGM Display 0.3.1** RP2040 firmware. The matched F7 update, FAP and UF2 are available in the [F7 0.3 test pre-release](https://github.com/ANTONiO-eagle/community-vgm-display/releases/tag/community-vgm-f7-v0.3.0-preview) with SHA-256 checksums.

**Device-owner hardware test (2026-12-04):** the owner [reported a working combination](https://github.com/ANTONiO-eagle/community-vgm-display/releases/tag/community-vgm-f7-v0.3.0-preview#hardware-compatibility) of a recent stock Unleashed developer build, `community_vgm_settings.fap`, and the VGM Display 0.3.1 UF2. The exact developer build version and commit were not provided. This result does not cover stable Unleashed 095 or the separate Community VGM F7 0.3 host image.

- **[Full matching F7/FAP source and review package](community-vgm-f7-source-0.3.zip)** — pinned base and submodules, patch, build/test scripts, test matrix, logs and flash measurements.
- **[Browse the complete F7/FAP patch](community-vgm-f7-0.3.patch)** — all sources added or modified for the matched build.
- **[Existing VGM Display 0.3.1 module source](https://github.com/ANTONiO-eagle/community-vgm-display/releases/tag/vgm-display-v0.3.1-preview)** — use `VGM.Display.0.3.1.tar.gz`, not the automatically generated source archive. See [Third-party notices](THIRD_PARTY_NOTICES.md).
- **[Upstream review comment](https://github.com/DarkFlippers/unleashed-firmware/pull/1245#issuecomment-7352835821)** — the materials are kept in this personal repository, outside Unleashed, and the complete source delta for the matched host/app replaces the partial legacy companion snapshot for this version. No upstream repository, PR or review thread was changed.

Save confirms the profile on Flipper microSD only, not a write or apply acknowledgement from the module. After reboot, open the settings app to reload the profile, then explicitly enable control only for the known compatible module. The older, separate Video Game Module Console issue is not claimed fixed.
