use operit_providers::chat::llmprovider::AIService::TokenCounts;
use operit_model::PromptTurn::PromptTurn;
use operit_util::stream::HotStream::MutableSharedStreamImpl;

pub struct MessageProcessingHookParams {
    pub chat_id: Option<String>,
    pub message_content: String,
    pub chat_history: Vec<PromptTurn>,
    pub workspace_path: Option<String>,
    pub max_tokens: i32,
    pub token_usage_threshold: f64,
    /// Real usage of the latest completed assistant turn, for cache-aware policies.
    pub last_assistant_usage: Option<TokenCounts>,
}

pub trait MessageProcessingController {
    fn cancel(&self);
}

pub struct MessageProcessingExecution<TController> {
    pub controller: TController,
    pub stream: MutableSharedStreamImpl<String>,
}
