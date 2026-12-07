// A proc macro that prints the token trees rustc's lexer and parser hand it.
extern crate proc_macro;
use proc_macro::{TokenStream, TokenTree};
fn walk(ts: TokenStream, depth: usize, out: &mut String) {
    for t in ts {
        let pad = "  ".repeat(depth);
        match t {
            TokenTree::Group(g) => { out.push_str(&format!("{pad}Group {:?}\n", g.delimiter())); walk(g.stream(), depth + 1, out); }
            TokenTree::Ident(i) => out.push_str(&format!("{pad}Ident {i}\n")),
            TokenTree::Punct(p) => out.push_str(&format!("{pad}Punct {} {:?}\n", p.as_char(), p.spacing())),
            TokenTree::Literal(l) => out.push_str(&format!("{pad}Literal {l}\n")),
        }
    }
}
#[proc_macro_attribute]
pub fn dump(_a: TokenStream, item: TokenStream) -> TokenStream {
    let mut s = String::new(); walk(item.clone(), 0, &mut s); eprint!("{s}"); item
}
