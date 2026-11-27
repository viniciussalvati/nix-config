# Sets the Ctrl+L to clear the screen, instead of just scrolling
$env.config.keybindings = ($env.config.keybindings | append
  { name: clear_screen
    modifier: control
    keycode: char_l
    mode: emacs
    event: { send: ClearScrollback }
  }
)

# Creates and enter the path specified
def --env mkcd [
  path: directory # The path to create and change to
]: nothing -> nothing { mkdir $path; cd $path }

# Strips double quotes from around a string
def strip-quotes [value]: [] {
  if ($value | str starts-with '"') and ($value | str ends-with '"') {
      parse '"{value}"' | get value.0
  } else { $value }
}

def parse-env-value [value] {
  $value
    | split row ':'
    | each { strip-quotes $in }
    | each {
        if $in == '$PATH' {
          $env.PATH
        } else {
          $in
        }
     }
    | flatten
}

# Imports environment variables
#
# The string should be lines in the format, quotes in value are optional
# `export NAME="VALUE"`
#
# That is the same format used by bash/zsh's env command
def --env import-env []: [
  string -> nothing
  list<string> -> nothing
] {
  let lines: list<string> = if ($in | describe) == "string" { $in | lines } else { $in }
  $lines
    | parse 'export {key}={value}'
    | update value { strip-quotes $in }
    | update value {|row|
      if $row.key == 'PATH' {
        $row.value | parse-env-value $in
      } else {
        $row.value
      }
    }
    | transpose -r -d | load-env $in
}

def "list alias" [...search: string, --name (-n): string, --expansion (-e): string] {
  mut result = scope aliases | select name expansion

  if ($search | length) != 0 {
    $result | find $"($search | str join ' ')"
  } else {
    if $name != null {
      $result = $result | where name =~ $name
    }

    if $expansion != null {
      $result = $result | where expansion =~ $expansion
    }

    $result
  }
}
