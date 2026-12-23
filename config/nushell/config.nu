$env.config.show_banner = "none"
$env.config.rm.always_trash = true
$env.config.edit_mode = "vi"
$env.config.cursor_shape.vi_insert = "block"
$env.config.cursor_shape.vi_normal = "block"
$env.config.completions.algorithm = "fuzzy"
$env.config.completions.sort = "smart"
$env.config.footer_mode = "always"
$env.PROMPT_COMMAND_RIGHT = ""
$env.config.table.mode = "compact"
$env.config.table.show_empty = false

# Can be overridden by passing a table to `| table --index/-i`
$env.config.table.index_mode = "never"

$env.config.table.padding.left = 0
$env.config.table.padding.right = 0
$env.config.table.header_on_separator = true

#use std/config light-theme
#$env.config = {color_config: (light-theme)}

$env.config.buffer_editor = "vim"

$env.LANG = "en_US.UTF-8"
$env.XKB_DEFAULT_MODEL = "pc104"
$env.XKB_DEFAULT_LAYOUT = "us"
$env.RLIMIT_RTPRIO = "88"
$env.PATH = $env.PATH | prepend [($env.HOME + "/.local/bin"), "/opt/homebrew/bin", "/home/linuxbrew/.linuxbrew/bin",($env.HOME + "/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/bin/"),($env.HOME + "/.cargo/bin"),($env.HOME + "/.dotnet/tools"),($env.HOME + "/.local/share/fnm/node-versions/lts/installation/bin"),($env.HOME + "/.deno/bin"), "/nix/var/nix/profiles/default/bin"] | uniq
if 'DEVSHELL_DIR' in $env {
  $env.PATH = ($env.PATH | prepend $"($env.DEVSHELL_DIR)/bin")
}
$env.XDG_DATA_HOME = $env.HOME + "/.local/share"
$env.XDG_CONFIG_HOME = $env.HOME + "/.config"
$env.XDG_STATE_HOME = $env.HOME + "/.local/state"
$env.XDG_CACHE_HOME = $env.HOME + "/.cache"
$env.XDG_DATA_DIRS = "/usr/local/share:/usr/share:" + $env.XDG_DATA_HOME + ":/var/lib/flatpak/exports/share:$XDG_DATA_HOME/flatpaks/exports/share:" + $env.HOME + "/.local/share/flatpak/exports/share:/home/linuxbrew/.linuxbrew/share"
$env.EDITOR = "vim"

$env.XCURSOR_SIZE = 24

$env.HISTSIZE = 1048576

$env.VIRTUAL_ENV_DISABLE_PROMPT = true

# $env.LLAMA_CPP_BASE_URL = 'http://cherubim.home.arpa:8080'
# $env.OLLAMA_BASE_URL = 'http://cherubim.home.arpa:11434'
$env.OLLAMA_BASE_URL = 'http://cherubim.ts.brainworm.homes:11434'

# https://github.com/jlcrochet/fast-completer
# $env.config.completions.external = {
#     enable: true
#     completer: {|place|
#         match $place.0 {
#             az | aws | gcloud | gh => {
#                 let completions = ^fast-completer --add-space --full-commands tsv ...$place.command
#                 if ($completions | is-not-empty) {
#                     $completions | lines | split column -n 2 "\t" value description
#                 }
#             }
#             # Optional: fall back to carapace
#             _ => {
#                 let completions = ^carapace $place.0 nushell ...$place.command
#                 if ($completions | is-not-empty) {
#                     $completions | from json
#                 }
#             }
#         }
#     }
# }

let fish_completer = {|place|
    fish --command $"complete '--do-complete=($place.command | str replace --all "'" "\\'" | str join ' ')'"
    | from tsv --flexible --noheaders --no-infer
    | rename value description
    | update value {|row|
      let value = $row.value
      let need_quote = ['\' ',' '[' ']' '(' ')' ' ' '\t' "'" '"' "`"] | any {$in in $value}
      if ($need_quote and ($value | path exists)) {
        let expanded_path = if ($value starts-with '~') {$value | path expand --no-symlink} else {$value}
        $'"($expanded_path | str replace --all "\"" "\\\"")"'
      } else {$value}
    }
}

$env.config = {
    completions: {
        external: {
            enable: true
            completer: $fish_completer
        }
    }
}

# let azpath = '/home/linuxbrew/.linuxbrew/share/fish/vendor_completions.d/az.fish'
# if ($azpath | open | find proxychains) == [] {
#   print ("WARNING" +
#   "\n\naz completions will NOT be proxied via tor..." +
#   "\nEdit " + $azpath)
# }

# alias vim = vimx

# Azure CLI wrapper
@complete external
def --wrapped --env az [...args] {
  $env.AZURE_CORE_OUTPUT = "jsonc"
  $env.AZURE_CORE_DISABLE_CONFIRM_PROMPT = true
  $env.AZURE_EXTENSION_USE_DYNAMIC_INSTALL = false

  if ($args.0? in ['login' 'ssh']) {
    ^az ...$args
    # ^proxychains4 -q az ...$args
  } else {
    $env.o = (^az ...$args)
    # $env.o = (^proxychains4 -q az ...$args)

    try {
      $env.o | from json
    } catch {
      $env.o
    }
  }
}

@complete external
def --wrapped --env kubectl [...args] {
  if ($args.0 != 'get') {
    ^kubectl ...$args
    # ^proxychains4 -q az ...$args
  } else {
    $env.o = (^kubectl ...$args -o json)
    # $env.o = (^proxychains4 -q az ...$args)

    try {
      $env.o | from json
    } catch {
      $env.o
    }
  }
}

def curlbash [...args] {
  let download = (^curl --proto '=https' --tlsv1.2 -sSfL ...$args)
  $download | less
  print ("Run script? (Y/n)")
  let user_input = (
    input -d 'y' | match $in {
      'Y' | 'y' | 'Yes' | 'yes' => true
      'N' | 'n' | 'No' | 'no' => false
    }
  )

  if ($user_input) {
    try {
      $download | bash
    }
  }
}

# This Linux-specific release metadata is not used by this configuration.
# let osrelease = (open /etc/os-release | parse --regex '(?P<key>[^=]*)=(?P<value>.*$)' | transpose -r )

$env.config.hooks.pre_prompt = (
  $env.config.hooks.pre_prompt? | default [] | append {||
    if (which direnv | is-empty) {
      return
    }
    direnv export json | from json | default {} | load-env
  }
)

# overlay use "~/.py_env/bin/activate.nu"
#overlay use "~/.config/nushell/nupm/nupm" --prefix
mkdir ($nu.data-dir | path join "vendor/autoload")
^mise activate nu | save -f ($nu.data-dir | path join "vendor/autoload/mise.nu")
