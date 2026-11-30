// agent-host: run a command as the child of "Agent Host.app", so background jobs started by launchd
// share one stable app identity (com.max.agent-host) for macOS privacy permissions instead of each
// tool asking on its own. It forwards termination signals to the child and exits with its status.
// Built into ~/Applications/Agent Host.app by scripts/build-agent-host.
#include <errno.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static volatile sig_atomic_t child;
static volatile sig_atomic_t pending;
static const int forwarded[] = {SIGTERM, SIGINT, SIGHUP, SIGQUIT};

static void forward(int sig) {
  if (child > 0)
    kill(child, sig);
  else
    pending = sig;  // arrived before the child started; sent once it has
}

int main(int argc, char *argv[]) {
  if (argc < 2) {
    fprintf(stderr, "usage: agent-host <command> [args...]\n");
    return 64;
  }
  struct sigaction sa = {0};
  sa.sa_handler = forward;
  sigemptyset(&sa.sa_mask);
  sa.sa_flags = SA_RESTART;
  for (size_t i = 0; i < sizeof forwarded / sizeof *forwarded; i++)
    sigaction(forwarded[i], &sa, NULL);

  pid_t pid;
  int err = posix_spawnp(&pid, argv[1], NULL, NULL, argv + 1, environ);
  if (err != 0) {
    fprintf(stderr, "agent-host: %s: %s\n", argv[1], strerror(err));
    return err == ENOENT ? 127 : 126;
  }
  child = pid;
  if (pending)
    kill(pid, pending);

  int status;
  while (waitpid(pid, &status, 0) < 0) {
    if (errno != EINTR) {
      fprintf(stderr, "agent-host: waitpid: %s\n", strerror(errno));
      return 1;
    }
  }
  if (WIFSIGNALED(status)) {
    // Die from the same signal, so launchd sees how the child ended
    int sig = WTERMSIG(status);
    signal(sig, SIG_DFL);
    kill(getpid(), sig);
    return 128 + sig;
  }
  return WEXITSTATUS(status);
}
