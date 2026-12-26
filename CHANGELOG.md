# Changelog
All notable changes to this project will be documented in this file. See [conventional commits](https://www.conventionalcommits.org/) for commit guidelines.

- - -
## [1.1.1](https://github.com/sravioli/mosaic.wz/compare/e61967ed2835e0c076e49b5bfe47190c718a3939..1.1.1) - 2026-12-26
#### Bug Fixes
- (**modules**) show ssh on Windows and strip control characters - ([a7c5d50](https://github.com/sravioli/mosaic.wz/commit/a7c5d50708b3396f7005c8ade8465835e6842a8d)) - sravioli
- (**types**) declare Mosaic.Options once - ([c16c314](https://github.com/sravioli/mosaic.wz/commit/c16c314a099d5e4d24948cf72d70db6a832d28c7)) - sravioli
#### Documentation
- rewrite the docs in plain language - ([e61967e](https://github.com/sravioli/mosaic.wz/commit/e61967ed2835e0c076e49b5bfe47190c718a3939)) - sravioli
#### Continuous Integration
- test against the current warp - ([1941c4a](https://github.com/sravioli/mosaic.wz/commit/1941c4a39a36c92d28b77c620a5902fadb4df205)) - sravioli
#### Refactoring
- (**types**) move .meta annotations into plugin/ - ([0936a8c](https://github.com/sravioli/mosaic.wz/commit/0936a8cfaa485fe1bcc9928e3ad492f9fd24252f)) - sravioli
#### Style
- (**readme**) realign tables - ([d398e7d](https://github.com/sravioli/mosaic.wz/commit/d398e7d408020fe3ea0237dafc9a7be6e78fb6f0)) - sravioli

- - -

## [1.1.0](https://github.com/sravioli/mosaic.wz/compare/30d7567978381dc1eb806f4aa9b9f70936196327..1.1.0) - 2026-12-14
#### Features
- (**config**) set a preset per module or group - ([7471067](https://github.com/sravioli/mosaic.wz/commit/7471067cc9efec97740d946a46daf33564b089ac)) - sravioli
- (**presets**) add tmux and split - ([b4b3376](https://github.com/sravioli/mosaic.wz/commit/b4b3376c6decad2927523571cc51f0b9ae02d1d2)) - sravioli
- (**presets**) add rainbow, airline and classic - ([c24ea99](https://github.com/sravioli/mosaic.wz/commit/c24ea996bd42da54f3d108732c3f56a359c74c62)) - sravioli
- (**tabs**) colour single tab components - ([634aa2b](https://github.com/sravioli/mosaic.wz/commit/634aa2b92de9a8187883adbf7f5ebc6802305ea1)) - sravioli
#### Bug Fixes
- (**badges**) count tabs behind a neutral glyph - ([7504009](https://github.com/sravioli/mosaic.wz/commit/7504009c979dc641c148e405933913968e2b50dc)) - sravioli
- (**git**) hide on remote cwds and stop walking the tree on every redraw - ([99fb14f](https://github.com/sravioli/mosaic.wz/commit/99fb14f554989f5905ab95657eb62b9a807c12a9)) - sravioli
- (**kube**) do not assign to the loop variable - ([35b35ed](https://github.com/sravioli/mosaic.wz/commit/35b35ed16426c47ffe50130fbbca7399ae294d8a)) - sravioli
- (**media**) compile the macOS AppleScript for a variable player - ([7c9f837](https://github.com/sravioli/mosaic.wz/commit/7c9f837ab29d9c0d12dfa21a81fb19aaa75eaef1)) - sravioli
- (**notice**) keep function accents out of wezterm.GLOBAL - ([1fa2cb0](https://github.com/sravioli/mosaic.wz/commit/1fa2cb0041696f46216f537bf3ce268678b0f3c0)) - sravioli
- (**palette**) merge config.colors without a colour scheme - ([74c2abe](https://github.com/sravioli/mosaic.wz/commit/74c2abe3d2b8c31b5e832da0ff7fe4f12111b85c)) - sravioli
- (**palette**) honour a preset's unseen = false - ([c57f5a4](https://github.com/sravioli/mosaic.wz/commit/c57f5a42245203a7d4c31185467c4e154457d368)) - sravioli
- (**powerline**) pad text-last right segments - ([607a41b](https://github.com/sravioli/mosaic.wz/commit/607a41b717c9540745e8c94d57f67d742fad79a8)) - sravioli
- (**render**) keep balanced fits in width and draw nil values as nothing - ([86cc7b8](https://github.com/sravioli/mosaic.wz/commit/86cc7b8ab25aa3f959c0b22330c9d9edbd9c5875)) - sravioli
- (**renderer**) make leader_inactive true while the leader is up - ([0017c07](https://github.com/sravioli/mosaic.wz/commit/0017c072523fc275024796cd3bfd628410e80575)) - sravioli
- (**tabs**) draw minimal's tabs when no preset is set - ([d7b24c8](https://github.com/sravioli/mosaic.wz/commit/d7b24c8598c23969c24346240c2ba631476ee16e)) - sravioli
#### Performance Improvements
- (**badges**) count at most once a second - ([cc75de1](https://github.com/sravioli/mosaic.wz/commit/cc75de1506320ed8a979ab4a0fd23ae2e7f3a83d)) - sravioli
- (**system**) reuse another window's reading before sampling - ([7ca8c9a](https://github.com/sravioli/mosaic.wz/commit/7ca8c9ae7018b5c8aa474092db79fb5aadfa01aa)) - sravioli
#### Documentation
- show preset mixing in the readme - ([3da406c](https://github.com/sravioli/mosaic.wz/commit/3da406c2b2e55b73e5a3e89369fc7bbd23be227e)) - sravioli
- document new presets, mixing and tab colours - ([7f08ef7](https://github.com/sravioli/mosaic.wz/commit/7f08ef7ea200a7546117ae374aeec20b02cf0860)) - sravioli
- add new preset and showcase screenshots - ([9aedde5](https://github.com/sravioli/mosaic.wz/commit/9aedde5f87e2dc29c0f0499543538d1cfdce4b17)) - sravioli
#### Tests
- cover new presets, mixing and tab colours - ([3ecda24](https://github.com/sravioli/mosaic.wz/commit/3ecda24e5bd28d6ccd3599e5dad5b83efb609a3d)) - sravioli
#### Continuous Integration
- test against the current warp - ([0260af7](https://github.com/sravioli/mosaic.wz/commit/0260af78dd3672c491bbd74b3822d806cbda3c01)) - sravioli
- pin release actions to commit SHAs - ([388ec9d](https://github.com/sravioli/mosaic.wz/commit/388ec9df1eeebd82ed9051cc1cf2a6cbeca7053b)) - sravioli
- install selene from its release binary - ([30d7567](https://github.com/sravioli/mosaic.wz/commit/30d7567978381dc1eb806f4aa9b9f70936196327)) - sravioli

- - -

## [1.0.1](https://github.com/sravioli/mosaic.wz/compare/ad731f221eb0de1605c5c57ee870211b111db60b..1.0.1) - 2026-11-22
#### Bug Fixes
- (**conditions**) compare is_default_workspace with the configured default - ([81313db](https://github.com/sravioli/mosaic.wz/commit/81313db5536d4f44c79fcd7f7c887e583bb8d463)) - sravioli
- (**config**) drop only the invalid options - ([b4af74d](https://github.com/sravioli/mosaic.wz/commit/b4af74d104791feef0f20e68b3cc7a0c36fad372)) - sravioli
- (**cwd**) cache per directory and add an interval option - ([6b2117e](https://github.com/sravioli/mosaic.wz/commit/6b2117e4f70339c20b2167610f04ee406a145365)) - sravioli
- (**powerline**) resolve right-side colors through the palette - ([f55cc4a](https://github.com/sravioli/mosaic.wz/commit/f55cc4a3e3227fe2b6bac52bbe5d90bef00fb9b0)) - sravioli
- (**render**) keep greedy fit within budget, share platform detection - ([71f3b0c](https://github.com/sravioli/mosaic.wz/commit/71f3b0caeb6070f79ebf29ac526294677b5352a4)) - sravioli
#### Documentation
- regenerate the API reference - ([dc42560](https://github.com/sravioli/mosaic.wz/commit/dc4256038384e73b3641b958a77531fa7592608b)) - sravioli
- retake the preset screenshots and load kanagawa from its remote - ([65ff7cd](https://github.com/sravioli/mosaic.wz/commit/65ff7cdeca2b45ce2df755d700c3ec4f1b5b9c5a)) - sravioli
- add minit.lua for reproducing bugs - ([b57b15f](https://github.com/sravioli/mosaic.wz/commit/b57b15fbd989942151afd9817bdf7d61a162c4fb)) - sravioli
#### Tests
- cover is_default_workspace, process icons and invalid options - ([67cd6e9](https://github.com/sravioli/mosaic.wz/commit/67cd6e9402fdd33b87c22089f39b59baf6434d6b)) - sravioli
#### Continuous Integration
- restore the sigil pin and the generated API reference - ([66a5de4](https://github.com/sravioli/mosaic.wz/commit/66a5de4153ec75424ab581e25f303879a8202030)) - sravioli
- pin warp to 1.0.1 - ([761622d](https://github.com/sravioli/mosaic.wz/commit/761622dc1d59213369ef79d562314cf96962377b)) - sravioli
- pin sibling plugins to the current heads - ([24cd011](https://github.com/sravioli/mosaic.wz/commit/24cd0116c0863dccba2a067c9c41711839fd8f70)) - sravioli
- pass the release tag to the shell through env - ([7465cd6](https://github.com/sravioli/mosaic.wz/commit/7465cd6b547c9ae346f2eb91f0244a7c1aa73bf3)) - sravioli
- release from the pushed tag and pin warden with drop_invalid - ([edc7048](https://github.com/sravioli/mosaic.wz/commit/edc704893f034e8ded65b57c00fa6d216399b36f)) - sravioli
- count only the plugin's own files in coverage - ([eb43e0a](https://github.com/sravioli/mosaic.wz/commit/eb43e0a25842e3503d4d63238192c164d08828f8)) - sravioli
- bump cocogitto/cocogitto-action from 3.11 to 4 in the actions group across 1 directory (#2) - ([98db6e1](https://github.com/sravioli/mosaic.wz/commit/98db6e13a954a76aa5e72b98b7fd21aa65f41729)) - [@sravioli](https://github.com/sravioli)
- adapt workflows to cocogitto-action v4 - ([0c14e31](https://github.com/sravioli/mosaic.wz/commit/0c14e31afca143fde4be9f6cdc011fe11d6d79d4)) - sravioli
- bump cocogitto/cocogitto-action - ([ad731f2](https://github.com/sravioli/mosaic.wz/commit/ad731f221eb0de1605c5c57ee870211b111db60b)) - dependabot[bot]
#### Refactoring
- (**cell**) truncate with warp's string helper - ([49b1c31](https://github.com/sravioli/mosaic.wz/commit/49b1c3154efbc2bbf10785a6966228d8778db4ca)) - sravioli
- (**icons**) take process icons from sigil - ([953431e](https://github.com/sravioli/mosaic.wz/commit/953431e8c892e61aa48cb33e88c8a1a6c9c1ab96)) - sravioli
- load log and ribbon from warp - ([842d1bd](https://github.com/sravioli/mosaic.wz/commit/842d1bdfa45d58b5f5de518389db7175b46b8744)) - sravioli
- take every glyph from sigil (#3) - ([fb93b76](https://github.com/sravioli/mosaic.wz/commit/fb93b768b098049d2ec4cf32f9ee18f6f1ad4232)) - [@sravioli](https://github.com/sravioli)
- take every glyph from sigil - ([25695e5](https://github.com/sravioli/mosaic.wz/commit/25695e5d0c94097a3f27da391362e9f90404a2c3)) - sravioli
- sample the system and shorten paths with warp - ([89e4bd6](https://github.com/sravioli/mosaic.wz/commit/89e4bd6d716ee374a21f91a2d5bb1fd2693478a5)) - sravioli

- - -

## [1.0.0](https://github.com/sravioli/mosaic.wz/compare/1ff6e76e6c360c8fc011577e106d101f479143b8..1.0.0) - 2026-11-16
#### Features
- (**api**) add public api and entry point - ([b2e3c01](https://github.com/sravioli/mosaic.wz/commit/b2e3c019eea4109ebb2535e64bd1684fd2ed43c2)) - sravioli
- (**config**) add option schema and integrations - ([acb68a8](https://github.com/sravioli/mosaic.wz/commit/acb68a8dacb50ac83f78235ed8337ae46acbc88e)) - sravioli
- (**doctor**) add diagnostic report - ([300b55b](https://github.com/sravioli/mosaic.wz/commit/300b55b6c745c7a6cbe418d5cbf7a8eec9f68b75)) - sravioli
- (**engine**) add paths, icons and palette - ([5bfa683](https://github.com/sravioli/mosaic.wz/commit/5bfa683d38ab5e13bb86103097e4596c9c059d5f)) - sravioli
- (**engine**) add deps, logger and store - ([cf580a0](https://github.com/sravioli/mosaic.wz/commit/cf580a04e5e0b7af88f3338f2847732b2ed24392)) - sravioli
- (**modules**) add built-in modules - ([7400924](https://github.com/sravioli/mosaic.wz/commit/74009240f69224edc09279ef1adb1851ec0e5018)) - sravioli
- (**presets**) add presets - ([68f4d1f](https://github.com/sravioli/mosaic.wz/commit/68f4d1fc809eef0b8de8b2675d13e0f42bd604d4)) - sravioli
- (**render**) add renderer and fitting - ([c9b0aca](https://github.com/sravioli/mosaic.wz/commit/c9b0aca980e081ddc17a7b28f8948c949d5d3e28)) - sravioli
- (**render**) add budget, conditions and center - ([3432b9f](https://github.com/sravioli/mosaic.wz/commit/3432b9fc0fe4b9c1f66886b12b57742d9132cebe)) - sravioli
- (**status**) add update-status handler - ([2b291bc](https://github.com/sravioli/mosaic.wz/commit/2b291bc6ed98461bb44ca81dbc7289d1697ec739)) - sravioli
- (**system**) add cpu, ram, network samplers - ([0d47b02](https://github.com/sravioli/mosaic.wz/commit/0d47b02574e8d7281e258ccf74e3387f9232ee1c)) - sravioli
- (**tabs**) add tab titles, content and badges - ([c4a07d7](https://github.com/sravioli/mosaic.wz/commit/c4a07d70d0848457540ebf919cf1e6a48ed95b09)) - sravioli
#### Bug Fixes
- (**scripts**) shoot in a nerd font - ([7ba203a](https://github.com/sravioli/mosaic.wz/commit/7ba203a381e92fc54bcc6f6e70e420174bf73824)) - sravioli
- (**scripts**) apply the scheme before the bar - ([2ef18c9](https://github.com/sravioli/mosaic.wz/commit/2ef18c9eb2ffc32ce9a2c15759d16ea1dd6c7c6f)) - sravioli
#### Documentation
- (**api**) name the gradient and tab-defaults table types - ([9dba587](https://github.com/sravioli/mosaic.wz/commit/9dba5878b4739889b09ea43cdfdfcacc39464a53)) - sravioli
- (**api**) regenerate the API reference - ([84a6d23](https://github.com/sravioli/mosaic.wz/commit/84a6d2375cf8574e395ebb487579de5382e5317d)) - sravioli
- (**api**) annotate the public api for apidoc - ([c1b5e42](https://github.com/sravioli/mosaic.wz/commit/c1b5e4296f04c0720c353cc0e0b01abe8f348f89)) - sravioli
- (**contributing**) document the signed-commit requirement - ([967ba64](https://github.com/sravioli/mosaic.wz/commit/967ba64289b801c858f254e4065d66b68ac516a8)) - sravioli
- (**readme**) link the references from a note - ([01ae45c](https://github.com/sravioli/mosaic.wz/commit/01ae45c0faa1749663264411fd5b2fd3f7e4d153)) - sravioli
- (**readme**) show the presets - ([0d32e43](https://github.com/sravioli/mosaic.wz/commit/0d32e43f4b2992823144b855f7b287ca1562d23a)) - sravioli
- adopt the shared community files - ([63dfe3c](https://github.com/sravioli/mosaic.wz/commit/63dfe3c3f8a30afc96e53454c1b3d772732bbad8)) - sravioli
- split the readme into docs/ - ([39e3a77](https://github.com/sravioli/mosaic.wz/commit/39e3a77fc8647c1a8ba4c3867d5bd50392bb1c34)) - sravioli
- add preset screenshots - ([d0da37f](https://github.com/sravioli/mosaic.wz/commit/d0da37f5e42fc8078364ac21c333480bf6c09cbf)) - sravioli
- add contributing guide and templates - ([e97fbeb](https://github.com/sravioli/mosaic.wz/commit/e97fbeb19c7fc23aa167d9c759cb318973a3f5ac)) - sravioli
- add readme and type stubs - ([c5ad9d5](https://github.com/sravioli/mosaic.wz/commit/c5ad9d5edbce211f5ca4066e4aa517a26619b3f9)) - sravioli
#### Tests
- (**bench**) add frame benchmark - ([2103a5e](https://github.com/sravioli/mosaic.wz/commit/2103a5e8a87c75a08db78e32e6313d76a49f8d96)) - sravioli
- add wezterm mock and specs - ([3fa05bd](https://github.com/sravioli/mosaic.wz/commit/3fa05bddd6c993f20117dec1aa9d32099f866c10)) - sravioli
#### Continuous Integration
- build the API reference from a majority of three LuaLS runs - ([926b61f](https://github.com/sravioli/mosaic.wz/commit/926b61feb238e59a17fdbe4ec0b81a1176b3d1b3)) - sravioli
- update the actions to the versions Dependabot proposed - ([017237f](https://github.com/sravioli/mosaic.wz/commit/017237f93e52cbfc2d1a69135339503b25c9737e)) - sravioli
- pin StyLua to 2.6.0 - ([a36aae7](https://github.com/sravioli/mosaic.wz/commit/a36aae77d3ab00eff5b567efb5a07493a512d10a)) - sravioli
- check text, commits and the api docs - ([b4e57f5](https://github.com/sravioli/mosaic.wz/commit/b4e57f530e95381dc8546fd5d0f5c6594106d7c2)) - sravioli
- add lint, test and release workflows - ([47268b5](https://github.com/sravioli/mosaic.wz/commit/47268b54e4295d608f4c79173b40165a153e1ce9)) - sravioli

- - -

Changelog generated by [cocogitto](https://github.com/cocogitto/cocogitto).