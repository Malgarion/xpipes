% XPIPE(1) xpipe | User Commands
% 
% 2026-12-02

# NAME

xpipe - run a command in parallel on batches of input lines

# SYNOPSIS

**xpipe** [**-j** *jobs*] [**-L** *lines*] [**-o**] [**-w**] [**--**] *command* [*argument* ...]

**xpipe -h**

# DESCRIPTION

**xpipe** reads standard input and sends consecutive batches of lines to
parallel instances of *command*. It includes a final unterminated line.
Empty input starts no commands.

By default, each batch starts a fresh process. **xpipe** buffers its
standard output and emits it as a group when the job finishes. Groups
are emitted in completion order. If a nonempty group ends without a
newline, **xpipe** inserts one before the next nonempty group.

**xpipe** invokes the command directly with the supplied arguments.
Option parsing stops at the command name. Use **--** to end option
parsing explicitly. Child processes inherit standard error.

# OPTIONS

**-j** *jobs*

:   Set the maximum number of concurrent jobs to a positive integer.
    The default is the number of logical CPUs available in the CPU
    affinity mask, falling back to the online CPU count and then to one.

**-L** *lines*

:   Set the maximum number of input lines per batch to a positive integer.
    The default is one. The last batch may contain fewer lines.
    **-w -o** ignores this option.

**-o**

:   Emit output in input batch order. Each batch starts a fresh command
    process and can begin feeding it before the complete batch arrives.
    The output of the earliest pending batch can stream as it arrives.
    Output from later batches can accumulate in memory while waiting.
    Standard output bytes are preserved, including missing final newlines.
    See **-w -o** for ordered file partitioning.

**-w**

:   Reuse a pool of command processes. Each worker can receive several
    batches through the same standard input stream. Workers receive EOF
    after their input is sent. **xpipe** merges complete output lines
    from different workers, so lines produced by one batch can be
    separated by another worker's output. A final unterminated line is
    emitted when its worker closes standard output. **xpipe** inserts a
    newline before the next nonempty output if needed.

**-w -o**

:   Split standard input into contiguous, roughly equal byte ranges
    adjusted to line boundaries. Run one command per nonempty range,
    subject to the job limit, and stream the output in range order.
    Standard input must be a regular file. For ordered piped input, use
    **-o**. This mode does not use temporary files.

**-h**

:   Print usage information and exit.

# EXIT STATUS

**0**
:   All commands succeeded, input was empty, or help was requested.

**1**
:   A child failed or **xpipe** encountered a runtime error, with the
    launch exceptions below.

**2**
:   Invalid command-line usage.

**126**
:   With **-w** alone, command launch failed with an error other than
    **ENOENT**.

**127**
:   With **-w** alone, command launch failed with **ENOENT**.

# EXAMPLES

Split a decompressed stream into batches of 32,000 lines and preserve
their order using up to 24 workers:

    cat file | xpipe -o -j 24 -L 32000 grep text

Reuse four workers and merge their complete output lines:

    xpipe -w -j 4 grep text < file

Process ordered partitions from a regular file:

    xpipe -w -o -j 4 grep text < file
