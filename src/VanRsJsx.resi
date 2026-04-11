type element = VanRsElement.child

type component<'props> = 'props => element
type componentLike<'props, 'return> = 'props => 'return

let jsx: (component<'props>, 'props) => element
let jsxKeyed: (component<'props>, 'props, ~key: string=?, unit) => element
let jsxs: (component<'props>, 'props) => element
let jsxsKeyed: (component<'props>, 'props, ~key: string=?, unit) => element

let array: array<element> => element
let null: element
let string: string => element
let int: int => element
let float: float => element

type fragmentProps = {children?: element}

let jsxFragment: component<fragmentProps>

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

module Elements: {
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

  let jsx: (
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
  ) => element

  let jsxKeyed: (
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
    unit,
  ) => element

  let jsxs: (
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
  ) => element

  let jsxsKeyed: (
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
    unit,
  ) => element

  let someElement: element => option<element>
}
