// Keep the work profile selected when launched from Finder, Spotlight, or Dock.
#include <mach-o/dyld.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

int main(int argc, char **argv) {
    char own_path[PATH_MAX], executable[PATH_MAX], profile[PATH_MAX];
    char codex_home[PATH_MAX], app_data[PATH_MAX], user_data_arg[PATH_MAX + 32];
    uint32_t length = sizeof(own_path);
    const char *home = getenv("HOME");
    if (!home || _NSGetExecutablePath(own_path, &length) != 0 ||
        !realpath(own_path, executable)) return 1;
    char *slash = strrchr(executable, '/');
    if (!slash) return 1;
    *slash = '\0';
    if (strlen(executable) + strlen("/ChatGPT") >= sizeof(executable)) return 1;
    strcat(executable, "/ChatGPT");
    if ((size_t)snprintf(profile, sizeof(profile), "%s/Library/Application Support/ChatGPT Profiles/Work", home) >= sizeof(profile) ||
        (size_t)snprintf(codex_home, sizeof(codex_home), "%s/codex", profile) >= sizeof(codex_home) ||
        (size_t)snprintf(app_data, sizeof(app_data), "%s/app", profile) >= sizeof(app_data)) return 1;
    snprintf(user_data_arg, sizeof(user_data_arg), "--user-data-dir=%s", app_data);
    umask(077);
    if (setenv("CODEX_HOME", codex_home, 1) ||
        setenv("CODEX_ELECTRON_USER_DATA_PATH", app_data, 1) ||
        setenv("CODEX_SPARKLE_ENABLED", "false", 1)) return 1;
    char **args = calloc((size_t)argc + 2, sizeof(char *));
    if (!args) return 1;
    args[0] = executable;
    for (int i = 1; i < argc; ++i) args[i] = argv[i];
    args[argc] = user_data_arg;
    execv(executable, args);
    perror("Could not start ChatGPT GAMMA");
    return 1;
}
