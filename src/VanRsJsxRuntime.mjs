import * as VanRs from "./VanRs.res.mjs";

const SVG_NS = "http://www.w3.org/2000/svg";
const MATHML_NS = "http://www.w3.org/1998/Math/MathML";
const SVG_TAGS = new Set([
  "altGlyph", "altGlyphDef", "altGlyphItem", "animate", "animateMotion", "animateTransform",
  "circle", "clipPath", "colorProfile", "cursor", "defs", "desc", "discard", "ellipse",
  "feBlend", "feColorMatrix", "feComponentTransfer", "feComposite", "feConvolveMatrix",
  "feDiffuseLighting", "feDisplacementMap", "feDistantLight", "feDropShadow", "feFlood",
  "feFuncA", "feFuncB", "feFuncG", "feFuncR", "feGaussianBlur", "feImage", "feMerge",
  "feMergeNode", "feMorphology", "feOffset", "fePointLight", "feSpecularLighting",
  "feSpotLight", "feTile", "feTurbulence", "filter", "font", "foreignObject", "g", "glyph",
  "glyphRef", "hatch", "hatchpath", "hkern", "image", "line", "linearGradient", "marker", "mask",
  "mesh", "meshgradient", "meshpatch", "meshrow", "metadata", "mpath", "path", "pattern",
  "polygon", "polyline", "radialGradient", "rect", "set", "stop", "switch", "symbol", "text",
  "textPath", "tref", "tspan", "unknown", "use", "view", "vkern", "svg",
]);
const MATHML_TAGS = new Set([
  "math", "mi", "mn", "mo", "ms", "mtext", "mfrac", "mrow", "msqrt",
  "mroot", "msub", "msup", "msubsup", "munder", "mover", "munderover",
  "mmultiscripts", "mprescripts", "none", "mtable", "mtr", "mlabeledtr",
  "mtd", "maction", "menclose", "merror", "mpadded", "mphantom", "mphantom", "mstyle",
  "semantics", "annotation", "annotation-xml",
]);

/**
 * Determines whether a value is a state-like object used by the runtime.
 *
 * A value is considered a state object if it is a non-null object and it has its own
 * "core", "rawVal", and "oldVal" properties.
 *
 * @param {*} value - The value to test.
 * @returns {boolean} True if the value is a state object (has own "core", "rawVal", and "oldVal"); otherwise false.
 */
const isState = (value) =>
  value !== null &&
  typeof value === "object" &&
  /* val is defined on the prototype for both state and derived state */
  Object.getPrototypeOf(value) !== null &&
  Object.getOwnPropertyDescriptor(Object.getPrototypeOf(value), "val") !== undefined &&
  typeof value.rawVal !== "undefined" &&
  typeof value.oldVal !== "undefined";

/**
 * Determine whether a value represents a child-like object used by the runtime.
 *
 * The value is considered a child if it is a non-null object and has a "TAG"
 * property whose type is a string.
 *
 * @param {*} value - The value to test.
 * @returns {boolean} True if the value is a non-null object with a string "TAG" property, otherwise false.
 */
const isChild = (value) =>
  value !== null && typeof value === "object" && typeof value.TAG === "string";

/**
 * Determines whether a value is a DOM Node.
 *
 * Safely checks for the presence of the global Node constructor and uses
 * instanceof to verify the provided value, avoiding errors in non-DOM environments.
 *
 * @param {*} value - The value to test.
 * @returns {boolean} True if the value is a DOM Node; otherwise false.
 *
 * @example
 * ```JavaScript
 * isNode(document.createElement('div')); // true
 * isNode({}); // false
 * isNode(null); // false
 * isNode(undefined); // false
 * isNode("not a node"); // false
 * ```
 */
const isNode = (value) => typeof Node !== "undefined" && value instanceof Node;

/**
 * Normalize a custom element tag name to kebab-case.
 *
 * - If the name already contains a hyphen, it is returned unchanged (keeps
 *   valid custom element names intact).
 * - If the name contains uppercase letters, it is converted from camelCase or
 *   PascalCase to kebab-case by inserting hyphens at typical boundaries and
 *   lowercasing the result.
 *
 * Examples:
 *   normalizeCustomTagName('MyComponent')      // 'my-component'
 *   normalizeCustomTagName('my-component')     // 'my-component'
 *   normalizeCustomTagName('XMLHttpRequest')   // 'xml-http-request'
 *
 * @param {string} tagName - The tag name to normalize.
 * @returns {string} The normalized tag name in kebab-case, or the original
 *                   tagName if it already contains a hyphen or has no
 *                   uppercase letters.
 */
const normalizeCustomTagName = (tagName) => {
  if (tagName.includes("-")) {
    return tagName;
  }

  if (/[A-Z]/.test(tagName)) {
    return tagName
      .replace(/([a-z0-9])([A-Z])/g, "$1-$2")
      .replace(/([A-Z])([A-Z][a-z])/g, "$1-$2")
      .toLowerCase();
  }

  return tagName;
};

/**
 * Convert a JSX/React-style attribute name to the corresponding HTML attribute name.
 *
 * Maps common aliases used in JSX to their HTML equivalents (e.g. "className" -> "class",
 * "htmlFor" -> "for"). If the provided name has no known mapping, the original name is returned.
 *
 * @param {string} name - The attribute name to normalize.
 * @returns {string} The normalized HTML attribute name, or the original name if no mapping exists.
 *
 * @example
 * ```JavaScript
 * attrName('className'); // 'class'
 * attrName('htmlFor');   // 'for'
 * attrName('id');        // 'id' (no change)
 * attrName('dataValue'); // 'dataValue' (no change)
 * ```
 */
const attrName = (name) => {
  if (name === "className") {
    return "class";
  }
  if (name === "htmlFor") {
    return "for";
  }
  if (name === "dataSelected") {
    return "data-selected";
  }
  return name;
};

/**
 * Extracts a normalized event name from a handler/property name.
 *
 * Removes the first two characters (commonly the "on" prefix) and converts the remainder to lowercase.
 *
 * @param {string} name - The handler name, typically starting with "on" (e.g. "onClick").
 * @returns {string} The normalized, lowercase event name (e.g. "click"). Returns an empty string if the input is shorter than two characters.
 */
const eventName = (name) => name.slice(2).toLowerCase();

/**
 * Convert an arbitrary value into a VanRs "child" node suitable for the JSX runtime.
 *
 * Conversion rules:
 *  - null | undefined -> VanRs.nullChild
 *  - isChild(value) -> value (returned as-is)
 *  - isState(value) -> samples VanRs.raw(value) and maps:
 *      - string  -> VanRs.stateText(value)
 *      - number  -> Number.isInteger(sample) ? VanRs.stateInt(value) : VanRs.stateFloat(value)
 *      - boolean -> VanRs.stateBool(value)
 *      - other   -> VanRs.derived(() => toChild(VanRs.get(value)))
 *  - Array -> VanRs.fragment(value.map(toChild))
 *  - isNode(value) -> VanRs.node(value)
 *  - string -> VanRs.text(value)
 *  - number -> Number.isInteger(value) ? VanRs.int(value) : VanRs.float(value)
 *  - boolean -> VanRs.bool(value)
 *  - function -> VanRs.derived(() => toChild(value()))
 *  - fallback -> VanRs.text(String(value))
 *
 * Note: relies on helper predicates (isChild, isState, isNode) and VanRs helpers
 * (raw, get, nullChild, text/int/float/bool, stateText/stateInt/stateFloat/stateBool,
 * node, fragment, derived).
 *
 * @param {*} value - The value to convert into a VanRs child.
 * @returns {*} A VanRs child representing the provided value.
 */
const toChild = (value) => {
  if (value === null || value === undefined) {
    return VanRs.nullChild;
  }

  if (isChild(value)) {
    return value;
  }

  if (isState(value)) {
    const sample = VanRs.raw(value);
    switch (typeof sample) {
      case "string":
        return VanRs.stateText(value);
      case "number":
        return Number.isInteger(sample)
          ? VanRs.stateInt(value)
          : VanRs.stateFloat(value);
      case "boolean":
        return VanRs.stateBool(value);
      default:
        return VanRs.derived(() => toChild(VanRs.get(value)));
    }
  }

  if (Array.isArray(value)) {
    return VanRs.fragment(value.map(toChild));
  }

  if (isNode(value)) {
    return VanRs.node(value);
  }

  if (typeof value === "string") {
    return VanRs.text(value);
  }

  if (typeof value === "number") {
    return Number.isInteger(value) ? VanRs.int(value) : VanRs.float(value);
  }

  if (typeof value === "boolean") {
    return VanRs.bool(value);
  }

  if (typeof value === "function") {
    return VanRs.derived(() => toChild(value()));
  }

  return VanRs.text(String(value));
};

/**
 * Normalize JSX children into an array of child nodes.
 *
 * - If children is null or undefined, returns an empty array.
 * - If children is an array, returns children.map(toChild).
 * - Otherwise converts the single value with toChild; if the result equals VanRs.nullChild, returns an empty array, otherwise returns an array containing that child.
 *
 * @param {*} children - A single child, an array of children, or null/undefined.
 * @returns {Array<*>} Array of normalized child nodes (the results of toChild).
 * @see toChild
 * @see VanRs.nullChild
 */
const toChildren = (children) => {
  if (children === undefined || children === null) {
    return [];
  }

  if (Array.isArray(children)) {
    return children.map(toChild);
  }

  const child = toChild(children);
  if (child === VanRs.nullChild) {
    return [];
  }
  return [child];
};

/**
 * Convert an attribute name/value pair into a static attribute representation using VanRs helpers.
 *
 * The attribute name is normalized with attrName(name) and the returned value depends on the type:
 *  - string: returns VanRs.attr(targetName, value)
 *  - number: returns VanRs.intAttr(targetName, value) if integer, otherwise VanRs.floatAttr(targetName, value)
 *  - boolean: returns VanRs.boolAttr(targetName, value)
 *  - null or undefined: returns null
 *  - any other type: returns VanRs.attr(targetName, String(value))
 *
 * @param {string} name - The attribute name to normalize.
 * @param {*} value - The attribute value to convert.
 * @returns {*|null} Result of the corresponding VanRs helper or null for null/undefined.
 */
const toStaticAttr = (name, value) => {
  const targetName = attrName(name);

  if (typeof value === "string") {
    return VanRs.attr(targetName, value);
  }

  if (typeof value === "number") {
    return Number.isInteger(value)
      ? VanRs.intAttr(targetName, value)
      : VanRs.floatAttr(targetName, value);
  }

  if (typeof value === "boolean") {
    return VanRs.boolAttr(targetName, value);
  }

  if (value === null || value === undefined) {
    return null;
  }

  return VanRs.attr(targetName, String(value));
};

/**
 * Create a VanRs "derived" attribute descriptor based on a sample value produced by the provided deriveValue function.
 *
 * The function samples deriveValue() once to infer the runtime type and selects the appropriate VanRs helper:
 *  - string  -> VanRs.derivedAttr
 *  - number  -> VanRs.derivedIntAttr (if integer) or VanRs.derivedFloatAttr (if non-integer)
 *  - boolean -> VanRs.derivedBoolAttr
 *  - other   -> coerces to string and uses VanRs.derivedAttr
 *
 * @param {string} name - The attribute name (will be converted via attrName before creating the descriptor).
 * @param {() => (string|number|boolean|any)} deriveValue - Zero-argument function returning the attribute's current value; sampled once for type inference. The returned descriptor will call this function to obtain up-to-date values.
 * @returns {object} A VanRs-derived attribute descriptor (specific shape depends on the inferred type).
 */
const toDerivedAttr = (name, deriveValue) => {
  const sample = deriveValue();
  const targetName = attrName(name);

  if (typeof sample === "string") {
    return VanRs.derivedAttr(targetName, deriveValue);
  }

  if (typeof sample === "number") {
    return Number.isInteger(sample)
      ? VanRs.derivedIntAttr(targetName, deriveValue)
      : VanRs.derivedFloatAttr(targetName, deriveValue);
  }

  if (typeof sample === "boolean") {
    return VanRs.derivedBoolAttr(targetName, deriveValue);
  }

  return VanRs.derivedAttr(targetName, () => String(deriveValue()));
};

/**
 * Create a VanRs attribute binding for a given attribute name based on the runtime type
 * of a state value.
 *
 * The function samples the state via VanRs.raw(stateValue) and normalizes the attribute
 * name with attrName(name). Behavior by sampled type:
 *  - string  -> VanRs.stateAttr(targetName, stateValue)
 *  - number  -> VanRs.stateIntAttr(targetName, stateValue) for integers, otherwise VanRs.stateFloatAttr
 *  - boolean -> VanRs.stateBoolAttr(targetName, stateValue)
 *  - other   -> VanRs.stateAttr(targetName, VanRs.derive(() => String(VanRs.get(stateValue))))
 *
 * @param {string} name - Attribute name to normalize and bind.
 * @param {*} stateValue - A VanRs-compatible state/signal whose raw sample and current value are used.
 * @returns {*} A VanRs attribute binding (one of stateAttr/stateIntAttr/stateFloatAttr/stateBoolAttr).
 */
const toStateAttr = (name, stateValue) => {
  const sample = VanRs.raw(stateValue);
  const targetName = attrName(name);

  if (typeof sample === "string") {
    return VanRs.stateAttr(targetName, stateValue);
  }

  if (typeof sample === "number") {
    return Number.isInteger(sample)
      ? VanRs.stateIntAttr(targetName, stateValue)
      : VanRs.stateFloatAttr(targetName, stateValue);
  }

  if (typeof sample === "boolean") {
    return VanRs.stateBoolAttr(targetName, stateValue);
  }

  return VanRs.stateAttr(
    targetName,
    VanRs.derive(() => String(VanRs.get(stateValue))),
  );
};

/**
 * Convert a JSX/virtual-DOM prop into a VanRs runtime attribute or event handler descriptor.
 *
 * - Returns null for special props "children", "key", and "ref".
 * - Event props (names starting with "on" and length > 2) are converted via eventName(name):
 *   - If value is a state (isState(value)) -> VanRs.stateOn(domEventName, value)
 *   - If value is a function -> VanRs.on(domEventName, value)
 *   - Otherwise -> null
 * - Non-event props:
 *   - If value is a state -> toStateAttr(name, value)
 *   - If value is a function -> toDerivedAttr(name, value)
 *   - Otherwise -> toStaticAttr(name, value)
 *
 * @param {string} name - Prop/attribute name.
 * @param {*} value - Prop value; may be a primitive, function (derived), or a state object.
 * @returns {?*} Runtime-specific attribute/handler descriptor, or null if the prop is ignored/unsupported.
 */
const toProp = (name, value) => {
  if (name === "children" || name === "key" || name === "ref") {
    return null;
  }

  if (name.startsWith("on") && name.length > 2) {
    const domEventName = eventName(name);
    if (isState(value)) {
      return VanRs.stateOn(domEventName, value);
    }
    if (typeof value === "function") {
      return VanRs.on(domEventName, value);
    }
    return null;
  }

  if (isState(value)) {
    return toStateAttr(name, value);
  }

  if (typeof value === "function") {
    return toDerivedAttr(name, value);
  }

  return toStaticAttr(name, value);
};

/**
 * Converts an object of props into an array of prop descriptors.
 *
 * Iterates over the object's own enumerable string-keyed properties (via Object.entries),
 * calls the helper toProp(name, value) for each entry, and accumulates non-null results
 * into an array. If props is null or undefined, an empty array is returned.
 *
 * @param {Object|null|undefined} props - The source props object to process.
 * @returns {Array} An array of prop objects returned by toProp for each valid property.
 */
const collectProps = (props) => {
  if (props === null || props === undefined) {
    return [];
  }

  return Object.entries(props)
    .map(([name, value]) => toProp(name, value))
    .filter((prop) => prop !== null);
};

/**
 * Render a DOM/virtual node for the given tag using the VanRs runtime.
 *
 * Normalizes custom tag names, collects and normalizes props, converts children
 * to the runtime children representation, and delegates creation to either
 * VanRs.makeNs (for SVG namespace elements) or VanRs.make.
 *
 * @function renderDomElement
 * @param {string} tagName - The tag name to render; custom names are normalized.
 * @param {Object} [props] - Props/attributes for the element. May include `children`.
 * @param {*} [props.children] - Children passed to the element; converted via toChildren.
 * @returns {*} The node produced by VanRs.make or VanRs.makeNs (runtime/virtual node).
 */
const renderDomElement = (tagName, props) => {
  const normalizedTag = normalizeCustomTagName(tagName);
  const propList = collectProps(props);
  const children = toChildren(props?.children);

  // SVG tags are case-sensitive (camelCase like clipPath, linearGradient);
  // use the raw tagName for SVG_TAGS lookup but the normalized tag for HTML.
  if (SVG_TAGS.has(tagName)) {
    return VanRs.makeNs(SVG_NS, propList, tagName, children);
  }
  if (MATHML_TAGS.has(normalizedTag)) {
    return VanRs.makeNs(MATHML_NS, propList, normalizedTag, children);
  }

  return VanRs.make(propList, normalizedTag, children);
};

/**
 * JSX runtime helper that renders a DOM element or invokes a functional component.
 *
 * - If `component` is a string, delegates to `renderDomElement(component, props)`.
 * - If `component` is a function, calls `component(props ?? {})`.
 *
 * @param {string|Function} component - A DOM tag name (e.g., "div") or a functional component that accepts props.
 * @param {Object} [props] - Optional props passed to the DOM renderer or component.
 * @returns {*} The result returned by `renderDomElement` or the invoked component.
 * @throws {Error} If `component` is neither a string nor a function.
 */
export const jsx = (component, props) => {
  if (typeof component === "string") {
    return renderDomElement(component, props);
  }

  if (typeof component === "function") {
    return component(props ?? {});
  }

  throw new Error("VanRs JSX received an unsupported component value");
};

/**
 * Alias of `jsx` that forwards the provided component and props to the JSX factory.
 *
 * @param {Function|string|Object} component - Component constructor, tag name, or factory to render.
 * @param {Object} [props] - Props to pass to the component.
 * @returns {*} The result of invoking `jsx` with the given component and props.
 * @see jsx
 */
export const jsxs = (component, props) => jsx(component, props);

/**
 * Compatibility wrapper for keyed JSX calls that delegates to `jsx`.
 *
 * Accepts a component, props, and an optional key parameter for compatibility with keyed JSX emitters.
 * The `_key` parameter is accepted but ignored by this runtime; the call simply forwards to `jsx(component, props)`.
 *
 * @param {string|Function|Object} component - The element type or component to create.
 * @param {Record<string, any>} [props] - Props/attributes for the element.
 * @param {*} [_key] - Optional reconciliation key (ignored).
 * @returns {*} The value returned by `jsx(component, props)`.
 */
export const jsxKeyed = (component, props, _key) => jsx(component, props);

/**
 * Wrapper that creates a JSX element by delegating to `jsx`.
 *
 * Accepts an explicit key parameter for keyed-children compatibility but ignores it,
 * forwarding only the component and props to `jsx`.
 *
 * @param {Function|string|Object} component - Component constructor, functional component, or intrinsic element tag.
 * @param {Object} [props] - Props to pass to the component.
 * @param {*} [_key] - Optional unique key for keyed elements; intentionally ignored.
 * @returns {*} The value returned by `jsx(component, props)` (typically a JSX/React element).
 */
export const jsxsKeyed = (component, props, _key) => jsx(component, props);

/**
 * Convert a JSX fragment props object into the appropriate runtime child representation.
 *
 * Behaviors:
 * - If props is falsy or props.children is null/undefined, returns VanRs.nullChild.
 * - If props.children is already a child node (isChild returns true), returns it unchanged.
 * - If props.children is an array, maps each element through toChild and returns VanRs.fragment(mappedChildren).
 * - Otherwise converts the single child via toChild and returns that result.
 *
 * @param {Object} [props] - The props object passed to a JSX fragment. May be undefined.
 * @param {*} [props.children] - The children value produced by JSX (single child, array, null, or undefined).
 * @returns {*} A child node, a fragment node (from VanRs.fragment), or VanRs.nullChild.
 * @see isChild
 * @see toChild
 * @see VanRs.fragment
 */
export const jsxFragment = (props) => {
  const children = props?.children;
  if (children === undefined || children === null) {
    return VanRs.nullChild;
  }

  if (isChild(children)) {
    return children;
  }

  if (Array.isArray(children)) {
    return VanRs.fragment(children.map(toChild));
  }

  return toChild(children);
};
