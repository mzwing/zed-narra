//! Zed extension for the Narra programming language

mod narrac;

use zed_extension_api::{self as zed, LanguageServerId, Result};

struct NarraExtension;

impl zed::Extension for NarraExtension {
    fn new() -> Self {
        Self
    }

    fn language_server_command(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<zed::Command> {
        narrac::command_for_worktree(language_server_id, worktree)
    }

    fn language_server_initialization_options(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<Option<zed::serde_json::Value>> {
        Ok(narrac::settings_for_worktree(language_server_id, worktree)?.initialization_options)
    }

    fn language_server_workspace_configuration(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<Option<zed::serde_json::Value>> {
        Ok(narrac::settings_for_worktree(language_server_id, worktree)?.settings)
    }
}

mod registration {
    zed_extension_api::register_extension!(super::NarraExtension);
}
