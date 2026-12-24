#compdef build.sh

# Zsh completion for Luke's Rocket Launcher build script
# Place this file in your zsh completion directory or source it

_build_sh() {
    local curcontext="$curcontext" state line
    typeset -A opt_args

    _arguments -C \
        '1: :->command' \
        '2: :->subcommand' \
        '--preset: :->preset' \
        '--help[Show help]' \
        '-h[Show help]' \
        '-v[Verbose output]'

    case $state in
        command)
            local commands=(
                'help:Show help'
                'configure:Configure project and select board'
                'build:Build project'
                'test:Run tests'
                'clean:Clean build files'
                'format:Format source code'
                'status:Show project status'
                'boards:List supported boards'
                'board:Change board selection'
                'firmware:Build firmware for current board'
                'sim:Build and launch SimulIDE'
                'upload:Upload to current board'
                'monitor:Open serial monitor for current board'
                'pio-clean:Clean PlatformIO files'
                'all:Configure + build + tests'
            )
            _describe -t commands 'build.sh commands' commands
            ;;
        subcommand)
            case $words[2] in
                board)
                    local board_options=(
                        'uno_hw:Arduino UNO R3 (ATmega328P)'
                        'uno_r4_minima:Arduino UNO R4 Minima (Renesas RA4M1)'
                        'simulide:Simulation Environment'
                    )
                    _describe -t board_options 'board options' board_options
                    ;;
                --preset)
                    local preset_options=(
                        'default:Full build with tests and PlatformIO integration'
                        'release:Optimized release build'
                        'tests-only:Unit tests only (no PlatformIO)'
                        'minimal:Minimal build (no tests, no PlatformIO)'
                    )
                    _describe -t preset_options 'preset options' preset_options
                    ;;
            esac
            ;;
        preset)
            local preset_options=(
                'default:Full build with tests and PlatformIO integration'
                'release:Optimized release build'
                'tests-only:Unit tests only (no PlatformIO)'
                'minimal:Minimal build (no tests, no PlatformIO)'
            )
            _describe -t preset_options 'preset options' preset_options
            ;;
    esac
}

# Register the completion function
compdef _build_sh build.sh
compdef _build_sh ./scripts/build.sh
compdef _build_sh ./build.sh

# Also complete for the script name without extension
compdef _build_sh build
compdef _build_sh ./scripts/build
compdef _build_sh ./build
