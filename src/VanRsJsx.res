type element = VanRsElement.child

type component<'props> = 'props => element
type componentLike<'props, 'return> = 'props => 'return

@module("./VanRsJsxRuntime.mjs")
external jsx: (component<'props>, 'props) => element = "jsx"

@module("./VanRsJsxRuntime.mjs")
external jsxKeyed: (component<'props>, 'props, ~key: string=?, @ignore unit) => element = "jsxKeyed"

@module("./VanRsJsxRuntime.mjs")
external jsxs: (component<'props>, 'props) => element = "jsxs"

@module("./VanRsJsxRuntime.mjs")
external jsxsKeyed: (component<'props>, 'props, ~key: string=?, @ignore unit) => element = "jsxsKeyed"

let array = (items: array<element>): element => VanRsElement.Fragment(items)
let null: element = VanRsElement.Null
let string = (value: string): element => VanRsElement.Text(value)
let int = (value: int): element => VanRsElement.Int(value)
let float = (value: float): element => VanRsElement.Float(value)

type fragmentProps = {children?: element}

@module("./VanRsJsxRuntime.mjs")
external jsxFragment: component<fragmentProps> = "jsxFragment"

type baseDomProps<
  'className,
  'id,
  'type_,
  'name,
  'value,
  'placeholder,
  'href,
  'src,
  'alt,
  'title,
  'role,
  'htmlFor,
  'checked,
  'disabled,
  'hidden,
  'selected,
  'dataSelected,
  'onClick,
  'onInput,
  'onSubmit,
  'onChange,
  'onKeyDown,
  'children,
> = {
  className?: 'className,
  id?: 'id,
  @as("type")
  type_?: 'type_,
  name?: 'name,
  value?: 'value,
  placeholder?: 'placeholder,
  href?: 'href,
  src?: 'src,
  alt?: 'alt,
  title?: 'title,
  role?: 'role,
  htmlFor?: 'htmlFor,
  checked?: 'checked,
  disabled?: 'disabled,
  hidden?: 'hidden,
  selected?: 'selected,
  dataSelected?: 'dataSelected,
  onClick?: 'onClick,
  onInput?: 'onInput,
  onSubmit?: 'onSubmit,
  onChange?: 'onChange,
  onKeyDown?: 'onKeyDown,
  children?: 'children,
}

module Elements = {
  type props<
    'className,
    'id,
    'type_,
    'name,
    'value,
    'placeholder,
    'href,
    'src,
    'alt,
    'title,
    'role,
    'htmlFor,
    'checked,
    'disabled,
    'hidden,
    'selected,
    'dataSelected,
    'onClick,
    'onInput,
    'onSubmit,
    'onChange,
    'onKeyDown,
    'children,
  > =
    baseDomProps<
      'className,
      'id,
      'type_,
      'name,
      'value,
      'placeholder,
      'href,
      'src,
      'alt,
      'title,
      'role,
      'htmlFor,
      'checked,
      'disabled,
      'hidden,
      'selected,
      'dataSelected,
      'onClick,
      'onInput,
      'onSubmit,
      'onChange,
      'onKeyDown,
      'children,
    >

  @module("./VanRsJsxRuntime.mjs")
  external jsx: (
    string,
    props<
      'className,
      'id,
      'type_,
      'name,
      'value,
      'placeholder,
      'href,
      'src,
      'alt,
      'title,
      'role,
      'htmlFor,
      'checked,
      'disabled,
      'hidden,
      'selected,
      'dataSelected,
      'onClick,
      'onInput,
      'onSubmit,
      'onChange,
      'onKeyDown,
      'children,
    >,
  ) => element = "jsx"

  @module("./VanRsJsxRuntime.mjs")
  external jsxKeyed: (
    string,
    props<
      'className,
      'id,
      'type_,
      'name,
      'value,
      'placeholder,
      'href,
      'src,
      'alt,
      'title,
      'role,
      'htmlFor,
      'checked,
      'disabled,
      'hidden,
      'selected,
      'dataSelected,
      'onClick,
      'onInput,
      'onSubmit,
      'onChange,
      'onKeyDown,
      'children,
    >,
    ~key: string=?,
    @ignore unit,
  ) => element = "jsxKeyed"

  @module("./VanRsJsxRuntime.mjs")
  external jsxs: (
    string,
    props<
      'className,
      'id,
      'type_,
      'name,
      'value,
      'placeholder,
      'href,
      'src,
      'alt,
      'title,
      'role,
      'htmlFor,
      'checked,
      'disabled,
      'hidden,
      'selected,
      'dataSelected,
      'onClick,
      'onInput,
      'onSubmit,
      'onChange,
      'onKeyDown,
      'children,
    >,
  ) => element = "jsxs"

  @module("./VanRsJsxRuntime.mjs")
  external jsxsKeyed: (
    string,
    props<
      'className,
      'id,
      'type_,
      'name,
      'value,
      'placeholder,
      'href,
      'src,
      'alt,
      'title,
      'role,
      'htmlFor,
      'checked,
      'disabled,
      'hidden,
      'selected,
      'dataSelected,
      'onClick,
      'onInput,
      'onSubmit,
      'onChange,
      'onKeyDown,
      'children,
    >,
    ~key: string=?,
    @ignore unit,
  ) => element = "jsxsKeyed"

  external someElement: element => option<element> = "%identity"
}
