//! The tokens stage, written by a Rust program on stable: an attribute macro gets the function's tokens and gives
//! others back. Here every `a * a` (the same name twice) becomes `a * a * a`: sum of squares turns into sum of cubes.
use proc_macro::TokenStream;
use quote::quote;
use syn::visit_mut::VisitMut;

struct Cube;

fn same(l: &syn::Expr, r: &syn::Expr) -> bool {
    quote!(#l).to_string() == quote!(#r).to_string()
}

impl VisitMut for Cube {
    fn visit_expr_mut(&mut self, e: &mut syn::Expr) {
        syn::visit_mut::visit_expr_mut(self, e);
        if let syn::Expr::Binary(b) = e
            && matches!(b.op, syn::BinOp::Mul(_))
            && same(&b.left, &b.right)
        {
            let l = &b.left;
            *e = syn::parse_quote!(#l * #l * #l);
        }
    }
}

#[proc_macro_attribute]
pub fn cube(_: TokenStream, item: TokenStream) -> TokenStream {
    let mut f = syn::parse_macro_input!(item as syn::ItemFn);
    Cube.visit_item_fn_mut(&mut f);
    quote!(#f).into()
}
