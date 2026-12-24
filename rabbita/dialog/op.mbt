///|
extenum @cmd.Extension += {
  DialogShow(String, Bool)
  DialogClose(String, String?)
  DialogRequestClose(String, String?)
}

///|
let op : @cmd.Op = @cmd.Op()
  ..on_invoke(op_invoke)
  ..on_debug(extension => {
    match extension {
      DialogShow(id, modal) =>
        Repr::ctor("DialogShow", [(None, Repr(id)), (None, Repr(modal))])
      DialogClose(id, return_value) =>
        Repr::ctor("DialogClose", [(None, Repr(id)), (None, Repr(return_value))])
      DialogRequestClose(id, return_value) =>
        Repr::ctor("DialogRequestClose", [
          (None, Repr(id)),
          (None, Repr(return_value)),
        ])
      _ => raise Unhandled
    }
  })

///|
#cfg(target="js")
fn op_invoke(
  extension : @cmd.Extension,
  _context : &@cmd.Context,
) -> @cmd.OpCont[Cmd] raise @cmd.Unhandled {
  match extension {
    DialogShow(id, modal) =>
      with_dialog(id, dialog => {
        if modal {
          dialog.show_modal()
        } else {
          dialog.show()
        }
      })
    DialogClose(id, return_value) =>
      with_dialog(id, dialog => {
        dialog.close(return_value=@js.Optional::from_option(return_value))
      })
    DialogRequestClose(id, return_value) =>
      with_dialog(id, dialog => {
        dialog.request_close(
          return_value=@js.Optional::from_option(return_value),
        )
      })
    _ => raise Unhandled
  }
}

///|
/// Act on a dialog once the page is drawn. An update between the command and
/// the drawing may already have removed the dialog, so there is nothing to do.
#cfg(target="js")
fn with_dialog(
  id : String,
  act : (@dom.HTMLDialogElement) -> Unit,
) -> @cmd.OpCont[Cmd] {
  AfterLayout(() => {
    if @dom.document().get_element_by_id(id).to_option() is Some(element) {
      act(element.to_html_element().unwrap().to_html_dialog_element().unwrap())
    }
    @cmd.none
  })
}

///|
#cfg(not(target="js"))
#warnings("-unused_error_type")
fn op_invoke(
  _ : @cmd.Extension,
  _context : &@cmd.Context,
) -> @cmd.OpCont[Cmd] raise @cmd.Unhandled {
  None
}
