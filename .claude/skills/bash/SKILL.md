---
name: bash
description: Apply comprehensive bash scripting standards including main function pattern, usage documentation, argument parsing, dependency checking, and error handling. Triggers when creating/editing .sh files, bash scripts, or discussing shell scripting, deployment scripts, automation tasks, or bash conventions.
metadata:
  version: 3.2.0
---

# Bash Best Practices Skill

This skill ensures all bash scripts follow enterprise-grade best practices for maintainability, reliability, and user-friendliness.

## When This Skill Applies

This skill should be automatically invoked when:
- Creating new bash scripts or shell scripts
- Editing existing .sh or .bash files
- User requests scripts for automation, deployment, backup, or system tasks
- Reviewing or refactoring bash code
- User mentions: bash, shell script, main function, argument parsing, script structure

## Script Complexity Guidelines

This skill recognizes two categories of scripts with different structural requirements:

### Simple Scripts
Scripts that do one simple thing well without unnecessary ceremony.

**Characteristics:**
- Less than ~30 lines of actual logic (excluding comments and whitespace)
- No command-line arguments required
- Single, focused purpose that's self-evident
- Linear flow or minimal branching
- Output is often consumed by other programs or scripts

**Examples:** Version detection, environment checks, data format conversion, simple calculations

**Structural Requirements:**
- Main function and guard clause: **Optional**
- Usage function: **Not needed** (no arguments to document)
- Argument parsing: **Not applicable**
- Color output: **Optional** (often unnecessary)
- Can use direct execution without function wrapping

### Ordinary Scripts
Scripts with broader scope requiring full structure for maintainability.

**Characteristics:**
- More than ~30 lines of logic OR
- Takes command-line arguments OR
- Multiple functions or complex branching OR
- Interactive use by humans OR
- Requires detailed documentation

**Examples:** Deployment tools, backup utilities, system maintenance scripts, development tools

**Structural Requirements:**
- Main function and guard clause: **Required**
- Usage function: **Required**
- Argument parsing: **Required** (if taking arguments)
- Full error handling: **Required**
- User-friendly output: **Required** (for interactive scripts)

## Core Principles to Apply

### For Ordinary Scripts

When writing ordinary scripts, ensure:

1. **Main function pattern with guard clause** - Every script must have a main() function
2. **Usage function** - Clear help documentation
3. **Argument parsing** - Structured option handling in main
4. **Dependency checking** - Explicit validation of required tools
5. **Strict mode + compact commands** - Start with `set -Eeuo pipefail` and an ERR trap; keep low-risk commands compact and reserve explicit handling for expected/unclear failures
6. **Function organization** - Correct ordering and single responsibility
7. **User-friendly output** - Structured output; ask the user whether they want colorization (color + emoji status indicators) before adding it
8. **Consistent syntax** - Use `[[ ]]` for tests and brace all variable references (`${var}`)

### For Simple Scripts

When writing simple scripts, ensure:

1. **Clear purpose comment** - Explain what the script does at the top
2. **Strict mode** - Start with `set -euo pipefail`; guard commands allowed to fail with `|| ...` and maybe-unset vars with `${var:-}`
3. **Proper exit codes** - 0 for success, non-zero for failure
4. **Error output to stderr** - Use `>&2` for error messages
5. **Variable safety** - Quote and brace variables (`"${var}"`), use `[[ ]]` tests, handle undefined cases

## Script Structure Templates

### Template for Ordinary Scripts

Every new bash script should follow this structure:

```bash
#!/usr/bin/env bash

# Strict mode: exit on error, error on unset variables, fail pipelines if any
# stage fails. -E lets the ERR trap fire inside functions too.
set -Eeuo pipefail

# Report the location of any unhandled failure so routine commands (cp, tar,
# mkdir, redirects) can stay compact — no per-command error wrappers needed.
trap 'echo "Error: unexpected failure at line ${LINENO} (exit $?)" >&2' ERR

# Global declarations
DEPENDENCIES=(jq curl git)  # List external tools needed
SCRIPT_NAME=$(basename "$0")
VERSION="1.0.0"

# Color definitions — include this block (and the emoji output functions) ONLY
# when the user has confirmed they want colorization support. Omit entirely for
# the plain, no-color/no-emoji variant.
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Allow users to disable colors
if [[ -n "${NO_COLOR:-}" ]] || [[ "${TERM:-}" == "dumb" ]]; then
    RED=""
    GREEN=""
    YELLOW=""
    BLUE=""
    NC=""
fi

function usage() {
    cat <<EOM

Brief description of what this script does.

usage: ${SCRIPT_NAME} [options]

options:
    -i|--input        <file>     Input file to process (required)
    -o|--output       <file>     Output file (optional, defaults to stdout)
    -v|--verbose                 Enable verbose output
    -h|--help                    Show this help message
    --version                    Show version information

dependencies: ${DEPENDENCIES[@]}

examples:
    ${SCRIPT_NAME} -i data.txt -o report.json
    ${SCRIPT_NAME} --input data.txt --verbose

EOM
    exit 1
}

# Business logic functions
function process_file() {
    local input="$1"
    local output="$2"
    local verbose="$3"

    # Implementation here
    echo "Processing ${input}..."
}

# Utility functions
function exit_on_missing_tools() {
    for cmd in "$@"; do
        if command -v "${cmd}" &>/dev/null; then
            continue
        fi
        printf "Error: Required tool '%s' is not installed or not in PATH\n" "${cmd}"
        exit 1
    done
}

# main() is defined last, immediately above the guard clause, so every
# function it calls is already defined above it.
function main() {
    # Default values
    local input_file=""
    local output_file=""
    local verbose=false

    # Parse arguments ($# guard keeps set -u happy when called with no args)
    while [[ $# -gt 0 ]]; do
        case $1 in
        -i | --input)
            shift
            input_file="$1"
            ;;
        -o | --output)
            shift
            output_file="$1"
            ;;
        -v | --verbose)
            verbose=true
            ;;
        --version)
            echo "${SCRIPT_NAME} version ${VERSION}"
            exit 0
            ;;
        -h | --help)
            usage
            ;;
        *)
            echo "Error: Unknown option '$1'"
            usage
            ;;
        esac
        shift
    done

    # Validate required arguments
    if [[ -z "${input_file}" ]]; then
        echo "Error: Input file is required" >&2
        usage
    fi

    # Check dependencies
    exit_on_missing_tools "${DEPENDENCIES[@]}"

    # Main script logic
    process_file "${input_file}" "${output_file}" "${verbose}"
}

# Guard clause - only execute main if script is run directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
    exit 0
fi
```

### Template for Simple Scripts

For scripts that do one simple thing without arguments:

```bash
#!/usr/bin/env bash
# Purpose: Determine version for CI builds based on git state
# Usage: determine-version.sh
# Output: Version string to stdout

# For simple scripts, direct execution is fine - no main() required.
# Strict mode applies to every script, simple ones included.
set -euo pipefail

# git describe exits nonzero when HEAD isn't tagged, so guard the assignment
# with || to keep set -e from aborting the script.
TAG=$(git describe --exact-match --tags HEAD 2>/dev/null) || TAG=""

if [[ -n "${TAG}" ]]; then
    # On a tag - use the tag as version
    echo "${TAG#v}"
else
    # Not on tag - determine from branch. Use ${var:-} so set -u doesn't abort
    # on CI variables that aren't defined in every context.
    if [[ -n "${GITHUB_HEAD_REF:-}" ]]; then
        # Pull request
        BRANCH="${GITHUB_HEAD_REF}"
    elif [[ -n "${GITHUB_REF_NAME:-}" ]]; then
        # Push to branch
        BRANCH="${GITHUB_REF_NAME}"
    else
        # Fallback to current branch
        BRANCH=$(git symbolic-ref -q --short HEAD 2>/dev/null) || BRANCH=""
        if [[ -z "${BRANCH}" ]]; then
            echo "Error: Unable to determine branch" >&2
            exit 1
        fi
    fi

    # Sanitize branch name for version string
    SANITIZED="${BRANCH//[^a-zA-Z0-9._-]/_}"
    echo "${SANITIZED}-SNAPSHOT"
fi
```

**Key points for simple scripts:**
- Clear purpose comment at the top
- `set -euo pipefail` right after the purpose comment
- Guard commands allowed to fail with `|| fallback` and maybe-unset vars with `${var:-}`
- Direct execution without main() wrapper
- Errors still go to stderr with >&2
- Meaningful exit codes (0 for success, non-zero for failure)
- Variables are still properly quoted and braced (`"${var}"`)
- Tests use `[[ ]]` rather than `[ ]`
- No need for usage() function when there are no arguments
- No need for color output when output is data

## Detailed Best Practices

### 1. Script Bootstrapping

#### Main Function Pattern
- **ALWAYS** use a `main` function as the entry point
- This enables safe sourcing by other scripts
- Provides clear structure and testability

#### The Guard Clause
```bash
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
    exit 0
fi
```
- Must be at the very end of the script
- Enables the script to be sourced without execution
- Always include explicit `exit 0` after main

### 2. Usage Function and Argument Parsing

#### Usage Function Requirements
- Must be defined before main() function
- Use heredoc for clean formatting
- Include: description, options, dependencies, examples
- Exit with status 1

#### Argument Parsing Best Practices
```bash
function main() {
    # Set defaults first
    local input_file=""
    local verbose=false

    # Parse with while loop and case ($# guard is set -u safe)
    while [[ $# -gt 0 ]]; do
        case $1 in
        -i | --input)
            shift
            input_file="$1"
            ;;
        -v | --verbose)
            verbose=true
            ;;
        -h | --help)
            usage
            ;;
        *)
            echo "Error: Unknown option '$1'"
            usage
            ;;
        esac
        shift
    done

    # Validate after parsing
    if [[ -z "${input_file}" ]]; then
        echo "Error: Input file is required" >&2
        usage
    fi
}
```

### 3. Dependency Declaration and Checking

#### Always Declare Dependencies
```bash
DEPENDENCIES=(jq curl git docker)
```

#### Check Before Use
```bash
function exit_on_missing_tools() {
    for cmd in "$@"; do
        if command -v "${cmd}" &>/dev/null; then
            continue
        fi
        printf "Error: Required tool '%s' is not installed or not in PATH\n" "${cmd}"
        exit 1
    done
}
```

#### Include in Usage
Show dependencies in the usage function so users know requirements upfront.

### 4. Function Organization

#### Correct Function Order (MANDATORY)
1. `usage()` - First after global declarations
2. Business logic functions - Core functionality
3. Utility functions - Generic helpers
4. `main()` - **Last function in the script**, immediately above the guard clause

**`main()` MUST be the last function defined in the script.** Every function that
`main()` calls — and every helper those call in turn — is therefore defined above it.
This keeps the entry point directly adjacent to the guard clause that invokes it, so a
reader scrolling to the bottom sees the orchestration (`main`) and its invocation
together, with all the building blocks already established above. It also removes any
ambiguity about definition-before-use: since `main "$@"` runs only after the entire
file has been sourced, placing `main()` last makes that ordering visually obvious rather
than relying on Bash's deferred name resolution.

**NEVER** add section comment headers like "# UTILITY FUNCTIONS". The code structure speaks for itself.

#### Function Design Principles
- **Single Responsibility**: Each function does one thing
- **Clear Inputs/Outputs**: Use local variables, return meaningful status
- **Descriptive Names**: Use verb-noun combinations (create_backup, validate_input)
- **Keep Small**: Break down functions longer than 50 lines
- **Use Local Variables**: Always declare with `local`

### 5. Error Handling

#### REQUIRE `set -euo pipefail`
Every script MUST enable strict mode immediately after the shebang (and, for simple
scripts, the purpose comment):

```bash
set -euo pipefail        # simple scripts
set -Eeuo pipefail       # ordinary scripts (functions + an ERR trap, see below)
```

- `set -e` — exit immediately when a command fails, unless its status is explicitly
  tested (in an `if`, `while`, `&&`/`||`, or negated with `!`).
- `set -u` — treat references to unset variables as an error instead of silently
  expanding to the empty string.
- `set -o pipefail` — a pipeline fails if **any** stage fails, not just the last.
- `set -E` (errtrace) — make an `ERR` trap fire inside functions too, not just at the
  top level. Required for the ERR-trap pattern below.

Because strict mode aborts the script on any unhandled nonzero exit, you do **not**
need to wrap every command in an `if`/`|| { ... }` block. Lean on it: reserve explicit
handling for failures that are *expected*, *recoverable*, or where the command's own
error message would be unclear — so the script can add context, recover, or emit a
meaningful exit code:

```bash
# Explicit handling for a clear message
if ! command; then
    echo "Error: Command failed" >&2
    exit 1
fi

# Chain with || for context
cd /some/directory || {
    echo "Error: Cannot change directory" >&2
    exit 1
}

# Capture and check
if ! output=$(command 2>&1); then
    echo "Error: Command failed: ${output}" >&2
    exit 1
fi
```

#### Keep Low-Risk Commands Compact
For operations that only fail in *extraordinary* circumstances — file copies, `mkdir`,
`tar`/`gzip`, `find`, redirects that create files — do **not** add explicit handling.
Strict mode aborts on failure, the command already prints a descriptive error to
stderr, and the ERR trap reports where it happened. Wrapping these in
`|| { print_error ...; exit 1; }` only adds noise and usually a *less* informative
message than the tool's own:

```bash
# Verbose — redundant under strict mode
if ! cp "${src}" "${dest}"; then
    print_error "Failed to stage ${src}"
    exit 1
fi
if ! tar -czf "${archive}" -C "${stage_dir}" .; then
    print_error "Failed to create archive"
    exit 1
fi

# Compact — strict mode + the command's own error + the ERR trap say enough
cp "${src}" "${dest}"
tar -czf "${archive}" -C "${stage_dir}" .
```

The same applies to building a file like a MANIFEST: let the redirects (`: > file`,
`>> file`) and checksum commands fail on their own instead of guarding each line.

#### Catch Unexpected Failures with an ERR trap
Pair strict mode with an `ERR` trap so an unhandled failure — which is now, by
definition, "extraordinary" — is reported clearly with its location:

```bash
set -Eeuo pipefail   # -E so the trap also fires inside functions
trap 'echo "Error: unexpected failure at line ${LINENO} (exit $?)" >&2' ERR
```

This is what makes the compact style safe. The trap fires **only** for unhandled
failures — a deliberate `exit 1` after your own `print_error`, or a command in a
tested context (`if`, `||`), does not trigger it. Keep the cleanup `trap ... EXIT`
alongside it; the two coexist.

#### Working With Strict Mode
`set -e` and `set -u` change how a few common idioms behave. Handle them deliberately
rather than disabling strict mode:

```bash
# A command that is ALLOWED to fail: neutralize its status with || true
matches=$(grep pattern file || true)

# A maybe-unset variable: supply a default so set -u doesn't abort
name="${NAME:-default}"
if [[ -n "${OPTIONAL_VAR:-}" ]]; then ...; fi

# An assignment from a command that may fail: guard it explicitly
value=$(some_command) || value=""

# Loop over positionals safely (bare "$1" would trip set -u with no args)
while [[ $# -gt 0 ]]; do ...; done
```

#### Error Handling Rules
- Enable strict mode at the top of every script (`set -Eeuo pipefail` for ordinary scripts)
- Install an `ERR` trap to report unexpected failures (line + exit code)
- Keep low-risk commands compact; add explicit handling only for expected, recoverable, or unclear failures
- Always redirect errors to stderr with `>&2`
- Provide context about what failed *when you handle it explicitly*
- Use meaningful exit codes
- Clean up temporary files with a `trap ... EXIT`

### 6. User-Friendly Output

#### Always Ask About Colorization First
Before generating an interactive/ordinary script, **ask the user whether they want
colorization support.** Do not assume — get an explicit answer.

The emoji status indicators (✅ / ❌ / ⚠️) go hand-in-hand with color: they are part
of the **affirmative** answer only.

- **Yes (colorization wanted)** → include the color definitions, the `NO_COLOR`
  handling block, and output functions with emoji status indicators.
- **No (colorization not wanted)** → omit the color variables entirely and use plain
  output functions with **no color codes and no emoji**.

#### Color Output (affirmative answer)
```bash
# Define colors at script top
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Respect NO_COLOR environment
if [[ -n "${NO_COLOR:-}" ]] || [[ "${TERM:-}" == "dumb" ]]; then
    RED="" GREEN="" YELLOW="" BLUE="" NC=""
fi
```

#### Output Functions (affirmative answer — color + emoji)
```bash
function print_header() {
    echo -e "${BLUE}=======================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}=======================${NC}"
}

function print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

function print_error() {
    echo -e "${RED}❌ Error: $1${NC}" >&2
}

function print_warning() {
    echo -e "${YELLOW}⚠️  Warning: $1${NC}"
}

function print_step() {
    local current="$1"
    local total="$2"
    local message="$3"
    echo -e "${YELLOW}[${current}/${total}] ${message}${NC}"
}
```

#### Output Functions (negative answer — plain, no color, no emoji)
```bash
function print_header() {
    echo "======================="
    echo "$1"
    echo "======================="
}

function print_success() {
    echo "$1"
}

function print_error() {
    echo "Error: $1" >&2
}

function print_warning() {
    echo "Warning: $1"
}

function print_step() {
    local current="$1"
    local total="$2"
    local message="$3"
    echo "[${current}/${total}] ${message}"
}
```

### 7. Keep Main Function Lean

Main should only:
1. Parse arguments
2. Validate inputs
3. Check dependencies
4. Call business functions
5. Handle high-level errors

Business logic belongs in separate functions.

### 8. Code Comments

#### Avoid Excessive Comments
- Well-named functions are self-documenting
- Only comment the "why", not the "what"
- Use comments for:
  - Complex algorithms
  - Non-obvious workarounds
  - Business logic rules
  - External API quirks

```bash
# Bad - Obvious comment
# Increment counter
counter=$((counter + 1))

# Good - Explains why
# Exponential backoff with jitter to prevent thundering herd
delay=$((2 ** attempt * 1000 + RANDOM % 1000))
```

## Script Generation Checklist

When generating a new script, verify:
- [ ] Shebang line: `#!/usr/bin/env bash`
- [ ] DEPENDENCIES array declared
- [ ] usage() function defined first
- [ ] main() function handles argument parsing
- [ ] Dependency checking with exit_on_missing_tools
- [ ] Guard clause at script end
- [ ] Strict mode enabled (`set -Eeuo pipefail`) with an `ERR` trap for unexpected failures
- [ ] Low-risk commands (cp, tar, mkdir, redirects) left compact, not over-wrapped
- [ ] Functions properly ordered (`main()` defined last, just above the guard clause)
- [ ] Local variables in functions
- [ ] Errors redirected to stderr
- [ ] Meaningful exit codes
- [ ] Asked the user about colorization; if affirmative, color + emoji indicators with NO_COLOR support, otherwise plain output
- [ ] `[[ ]]` used for tests instead of `[ ]` (SC2292)
- [ ] Named variable references braced: `"${var}"` (SC2250)

## Common Patterns

### Interactive Prompts
```bash
# Yes/no confirmation
read -p "Continue? (y/n): " -n 1 -r
echo
if [[ ! ${REPLY} =~ ^[Yy]$ ]]; then
    echo "Operation cancelled"
    exit 0
fi

# Menu selection
echo "Select an option:"
echo "1) Full backup"
echo "2) Incremental backup"
read -p "Enter choice (1-2): " choice

# Password (hidden)
read -s -p "Enter password: " password
echo  # Add newline
```

### Temporary Files
```bash
# Create temp file safely
temp_file=$(mktemp)
trap "rm -f '$temp_file'" EXIT

# Use temp directory
temp_dir=$(mktemp -d)
trap "rm -rf '$temp_dir'" EXIT
```

### Pipeline Error Handling
```bash
# pipefail already fails the pipeline if any stage fails; inspect PIPESTATUS
# when you need to know WHICH stage failed.
command1 | command2 | command3
if [[ "${PIPESTATUS[0]}" -ne 0 ]]; then
    echo "Error: command1 failed" >&2
    exit 1
fi
```

## Examples to Follow

When users request scripts for common tasks, apply these patterns:

### Backup Script
- Include timestamp in backup names
- Verify source exists before backup
- Check available disk space
- Provide progress feedback
- Clean up old backups based on retention

### Deployment Script
- Validate environment first
- Show clear step progression
- Roll back on failure
- Log all operations
- Provide summary at end

### Data Processing Script
- Validate input format
- Handle large files efficiently
- Provide progress indicators
- Support resume on failure
- Generate detailed reports

## Choosing Between Simple and Ordinary Scripts

### Decision Tree

Ask these questions to determine which pattern to use:

1. **Does the script take command-line arguments?**
   - YES → Use ordinary script pattern (needs usage() and parsing)
   - NO → Continue to question 2

2. **Is the logic more than ~30 lines (excluding comments)?**
   - YES → Use ordinary script pattern (needs structure)
   - NO → Continue to question 3

3. **Does it have multiple functions or complex branching?**
   - YES → Use ordinary script pattern (needs organization)
   - NO → Continue to question 4

4. **Will it be run interactively by humans who need help?**
   - YES → Use ordinary script pattern (needs user-friendly features)
   - NO → Continue to question 5

5. **Is it doing one simple, self-evident task?**
   - YES → Use simple script pattern
   - NO → Use ordinary script pattern

**When in doubt, use the ordinary pattern.** It's better to have structure you don't need than to need structure you don't have.

### Examples of Simple Scripts
- `determine-version.sh` - Outputs version string based on git state
- `check-env.sh` - Verifies environment variables are set
- `format-json.sh` - Reformats JSON from stdin to stdout
- `count-lines.sh` - Counts lines in specified file types
- `is-production.sh` - Returns 0 if on production branch

### Examples of Ordinary Scripts
- `deploy.sh` - Multi-step deployment with rollback
- `backup.sh` - Database backup with retention management
- `setup-dev.sh` - Developer environment initialization
- `test-runner.sh` - Configurable test execution
- `migrate-data.sh` - Data migration with validation

## Testing Scripts

Always test generated scripts for:
1. **Syntax**: `shellcheck -a script.sh`
2. **Undefined variables**: `set -u` is enabled — confirm no "unbound variable" errors on any code path
3. **Dependencies**: Run without required tools installed
4. **Error paths**: Test with invalid inputs
5. **Sourcing**: Verify guard clause works (for ordinary scripts)

## Remember

Every script you generate or modify should be production-ready:
- Maintainable by others
- Self-documenting through good structure
- Gracefully handles errors
- Provides helpful output
- Follows consistent patterns

These practices ensure scripts are professional, reliable, and user-friendly.
