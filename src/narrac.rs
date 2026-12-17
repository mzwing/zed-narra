use std::collections::HashMap;

use zed_extension_api::settings::{CommandSettings, LspSettings};
use zed_extension_api::{self as zed, LanguageServerId, Result};

const LANGUAGE_SERVER_ID: &str = "narrac";
const DEFAULT_BINARY: &str = "narrac";
const DEFAULT_ARGS: &[&str] = &["lsp"];

pub(crate) fn settings_for_worktree(
    language_server_id: &LanguageServerId,
    worktree: &zed::Worktree,
) -> Result<LspSettings> {
    ensure_server_id(language_server_id.as_ref())?;
    LspSettings::for_worktree(LANGUAGE_SERVER_ID, worktree)
}

pub(crate) fn command_for_worktree(
    language_server_id: &LanguageServerId,
    worktree: &zed::Worktree,
) -> Result<zed::Command> {
    let settings = settings_for_worktree(language_server_id, worktree)?;

    resolve_command(settings.binary.as_ref(), worktree.shell_env(), |binary| {
        worktree.which(binary)
    })
}

fn ensure_server_id(server_id: &str) -> Result<()> {
    if server_id != LANGUAGE_SERVER_ID {
        return Err(format!("unknown language server: {server_id}"));
    }

    Ok(())
}

fn resolve_command<F>(
    binary_settings: Option<&CommandSettings>,
    base_env: Vec<(String, String)>,
    which: F,
) -> Result<zed::Command>
where
    F: FnOnce(&str) -> Option<String>,
{
    let command = binary_settings
        .and_then(|settings| settings.path.as_deref())
        .filter(|path| !path.is_empty())
        .map(str::to_owned)
        .or_else(|| which(DEFAULT_BINARY))
        .ok_or_else(|| {
            "narrac not found on PATH; install Narra from https://github.com/lxsmnsyc/narra"
                .to_owned()
        })?;
    let args = binary_settings
        .and_then(|settings| settings.arguments.clone())
        .unwrap_or_else(|| DEFAULT_ARGS.iter().copied().map(str::to_owned).collect());
    let env = merge_env(
        base_env,
        binary_settings.and_then(|settings| settings.env.as_ref()),
    );

    Ok(zed::Command { command, args, env })
}

fn merge_env(
    mut base_env: Vec<(String, String)>,
    overrides: Option<&HashMap<String, String>>,
) -> Vec<(String, String)> {
    let Some(overrides) = overrides else {
        return base_env;
    };

    let mut extra = Vec::new();
    for (key, value) in overrides {
        if let Some((_, existing)) = base_env.iter_mut().find(|(k, _)| k == key) {
            existing.clone_from(value);
        } else {
            extra.push((key.as_str(), value.as_str()));
        }
    }
    extra.sort_unstable_by_key(|(key, _)| *key);
    base_env.extend(extra.into_iter().map(|(k, v)| (k.to_owned(), v.to_owned())));

    base_env
}

#[cfg(test)]
mod tests {
    use std::collections::HashMap;

    use super::{CommandSettings, Result, ensure_server_id, resolve_command};

    #[test]
    fn default_command_uses_which_and_lsp_subcommand() -> Result<()> {
        let base_env = vec![("PATH".to_owned(), "/usr/bin".to_owned())];
        let command = resolve_command(None, base_env.clone(), |binary| {
            (binary == "narrac").then(|| "/nix/store/narra/bin/narrac".to_owned())
        })?;

        assert_eq!(
            command.command, "/nix/store/narra/bin/narrac",
            "binary path should come from which"
        );
        assert_eq!(
            command.args,
            vec!["lsp".to_owned()],
            "default args should invoke lsp"
        );
        assert_eq!(
            command.env, base_env,
            "shell env should pass through unchanged"
        );

        Ok(())
    }

    #[test]
    fn missing_binary_without_override_returns_error() -> Result<()> {
        let Err(err) = resolve_command(None, Vec::new(), |_| None) else {
            return Err("expected missing narrac error".to_owned());
        };
        assert!(
            err.contains("narrac not found on PATH"),
            "unexpected error: {err}"
        );

        Ok(())
    }

    #[test]
    fn binary_settings_override_path_args_and_env() -> Result<()> {
        let settings = CommandSettings {
            path: Some("/custom/narrac".to_owned()),
            arguments: Some(vec!["lsp".to_owned(), "--full".to_owned()]),
            env: Some(HashMap::from([
                ("EXISTING".to_owned(), "updated".to_owned()),
                ("BETA".to_owned(), "2".to_owned()),
                ("ALPHA".to_owned(), "1".to_owned()),
            ])),
        };
        let base_env = vec![("EXISTING".to_owned(), "initial".to_owned())];

        let mut which_called = false;
        let command = resolve_command(Some(&settings), base_env, |_| {
            which_called = true;
            None
        })?;

        assert!(
            !which_called,
            "which should not run when binary.path is configured"
        );
        assert_eq!(
            command.command, "/custom/narrac",
            "configured path should win"
        );
        assert_eq!(
            command.args,
            vec!["lsp".to_owned(), "--full".to_owned()],
            "configured arguments should replace defaults",
        );
        assert_eq!(
            command.env,
            vec![
                ("EXISTING".to_owned(), "updated".to_owned()),
                ("ALPHA".to_owned(), "1".to_owned()),
                ("BETA".to_owned(), "2".to_owned()),
            ],
            "env overrides should update in place and append new keys sorted",
        );

        Ok(())
    }

    #[test]
    fn empty_configured_path_falls_back_to_which() -> Result<()> {
        let settings = CommandSettings {
            path: Some(String::new()),
            arguments: None,
            env: None,
        };

        let command = resolve_command(Some(&settings), Vec::new(), |_| {
            Some("/usr/local/bin/narrac".to_owned())
        })?;

        assert_eq!(
            command.command, "/usr/local/bin/narrac",
            "empty configured path should fall back to which"
        );

        Ok(())
    }

    #[test]
    fn ensure_server_id_validates_narrac() -> Result<()> {
        ensure_server_id("narrac")?;
        let Err(err) = ensure_server_id("other") else {
            return Err("expected unknown language server error".to_owned());
        };
        assert_eq!(
            err, "unknown language server: other",
            "error should name unknown server id"
        );

        Ok(())
    }
}
