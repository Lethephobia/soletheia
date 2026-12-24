use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};

#[derive(Default)]
#[flutter_rust_bridge::frb(opaque)]
pub struct VanitySearchControl {
    stopped: AtomicBool,
    attempts: AtomicU64,
}

impl VanitySearchControl {
    #[flutter_rust_bridge::frb(sync)]
    pub fn new() -> Self {
        Self::default()
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn cancel(&self) {
        self.stopped.store(true, Ordering::Relaxed);
    }

    /// Returns the number of checked addresses while the search is active.
    #[flutter_rust_bridge::frb(sync)]
    pub fn active_attempts(&self) -> Option<u64> {
        (!self.is_stopped()).then(|| self.attempts.load(Ordering::Relaxed))
    }

    pub(crate) fn is_stopped(&self) -> bool {
        self.stopped.load(Ordering::Relaxed)
    }

    pub(crate) fn record_attempt(&self) {
        self.attempts.fetch_add(1, Ordering::Relaxed);
    }

    /// Claims the match for storage unless cancellation won the race.
    pub(crate) fn finish(&self) -> bool {
        !self.stopped.swap(true, Ordering::Relaxed)
    }
}
