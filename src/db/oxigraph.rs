use oxigraph::store::Store;
use std::sync::Arc;

#[derive(Clone)]
pub struct  Db {
    pub store: Arc<Store>,
}

impl Db {
    pub fn new() -> Self{

        let path = std::env::var("DATA_DIR").unwrap_or_else(|_| "data".to_string());

        
        let store = Store::open(&path)
                                .expect("Failed to open persistent store");
        Self {
            store: Arc::new(store),
        }
    }
}