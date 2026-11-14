---@meta
-- Type definitions for the Rex Lua API, for lua-language-server.
-- Never loaded by Rex. Written by hand from
-- https://www.superlogical.com/rex/docs/reference/lua (2026-11-14).
-- Session/server method arguments: `rex api describe <method>`.

---------------------------------------------------------------------------
-- Shared types
---------------------------------------------------------------------------

---The context passed to actions, key functions, event handlers and timers.
---Fields Rex doesn't know are absent.
---@class RexContext
---@field session_id? string
---@field block_id? string
---@field client_id? string
---@field origin? string
---@field server? string

---@class RexKeyEvent
---@field keybinding string The key that was pressed.
---@field prefix? string[] For a sequence, the keys before the last one.

---@class RexBinding
---@field key string The key or sequence, without its mode.
---@field mode? string
---@field action? string
---@field fn? fun(ctx: RexContext, ev: RexKeyEvent): boolean?
---@field args? table
---@field source string Where it was bound, such as `keys.lua:3`.

---@class RexModeInfo
---@field name string
---@field exclusive boolean
---@field source string

---@class RexBindingFilter
---@field key? string
---@field mode? string
---@field action? string

---@class RexActionDef
---@field name string Lowercase letters, digits, and underscores.
---@field title string Shown in the command palette.
---@field run fun(ctx: RexContext, args: table): any
---@field description? string
---@field category? string Defaults to `Actions`.
---@field keywords? string Extra words for search.
---@field args? table<string, string>|table Argument types (`string`, `number`, `integer`, `boolean`, `object`, `array`, `any`, trailing `?` for optional), or a JSON Schema.
---@field repeats? boolean Run again while the key is held.

---@class RexHostDef
---@field label string
---@field endpoints? string[] Addresses, tried in order.
---@field endpoint? string A single address, in place of `endpoints`.
---@field id? string
---@field icon? string

---A Rex API call returns a result table, or `nil` and an error message.
---@alias RexCall fun(args?: table): table?, string?

---------------------------------------------------------------------------
-- rex.session / rex.block / rex.client
---------------------------------------------------------------------------

---Session methods. `session_id` is filled in when left out; other IDs are not.
---@class RexSessionApi
---@field view RexCall Return the session's windows, layouts, and blocks.
---@field list_blocks RexCall List every block and whether it is placed or detached.
---@field list_clients RexCall List the clients attached to the session.
---@field describe_block RexCall Return a block's placement and the methods it offers.
---@field new_window RexCall Create a window from a layout.
---@field new_split RexCall Create a split beside an existing block.
---@field new_block RexCall Create a block without placing it in a layout.
---@field new_layer RexCall Create a floating layer in a window.
---@field close_window RexCall Close a window and every block in it.
---@field close_layer RexCall Close a floating layer and every block in it.
---@field move_block RexCall Move a block into a new split beside another.
---@field swap_blocks RexCall Exchange the positions of two blocks.
---@field detach_block RexCall Remove a block from its layout without closing it.
---@field float_block RexCall Move a tiled block into a new floating layer.
---@field zoom_block RexCall Toggle or set whether a block fills its window.
---@field resize_pane RexCall Move the border between two blocks.
---@field resize_layer RexCall Set a floating layer's position and size.
---@field raise_layer RexCall
---@field lower_layer RexCall
---@field move_window RexCall Move a window in the tab order.
---@field focus_block RexCall
---@field focus_window RexCall
---@field focus_direction RexCall
---@field focus_next_pane RexCall
---@field focus_previous_pane RexCall
---@field focus_next_window RexCall
---@field focus_previous_window RexCall
---@field set_label RexCall Set the session's label.
---@field set_window_label RexCall
---@field set_block_label RexCall
---@field attach RexCall Change which session a script hears events from.
---@field detach RexCall
---@field help RexCall Describe the methods available through the session.

---@class RexBlockApi
local RexBlockApi = {}

---Calls a method on a block. `block_id` is filled in from the current block
---when left out. Terminal methods (creator `com.superlogical.terminal`):
---format, process, pwd, title, size, write, reset, resize, set_theme,
---program_status, list_dir.
---@param creator string Full name of the kind of block.
---@param method string
---@param args? table
---@return table? result
---@return string? err
function RexBlockApi.call(creator, method, args) end

---@class RexClientApi
local RexClientApi = {}

---Asks the client to perform one of its own actions, such as `pane.zoom`.
---In an action, queued actions run after `run` returns. Raises an error when
---there is no client to ask.
---@param name string
---@param args? table
function RexClientApi.queue(name, args) end

---------------------------------------------------------------------------
-- rex.layout
---------------------------------------------------------------------------

---@class RexTerminalOptions
---@field command? string[] Program and arguments. Without it, an interactive shell starts.
---@field shell? string The shell to use. `none` starts `command` directly.
---@field cwd? string
---@field initial_input? string Text typed into the terminal once it starts.
---@field exit? { on_completion?: boolean } `{ on_completion = false }` keeps the terminal open.

---@class RexLayoutBlockSpec
---@field flavor string Such as `com.superlogical.terminal.shell`.
---@field options? RexTerminalOptions|table
---@field label? string

---@alias RexLayout table

---@class RexLayoutApi
local RexLayoutApi = {}

---@param spec RexLayoutBlockSpec
---@return RexLayout
function RexLayoutApi.block(spec) end

---@param ratio number Share given to `a`, from 0 to 1.
---@param a RexLayout
---@param b RexLayout
---@return RexLayout
function RexLayoutApi.horizontal(ratio, a, b) end

---@param ratio number Share given to `a`, from 0 to 1.
---@param a RexLayout
---@param b RexLayout
---@return RexLayout
function RexLayoutApi.vertical(ratio, a, b) end

---------------------------------------------------------------------------
-- rex.exec
---------------------------------------------------------------------------

---@class RexExecOptions
---@field cwd? string Defaults to Rex's own.
---@field env? table<string, string|false> `false` removes a variable.
---@field clear_env? boolean Start from an empty environment.
---@field stdin? string|boolean A string to write, or (for `start`) `true` to keep stdin open.
---@field timeout? number Seconds until SIGTERM, then SIGKILL two seconds later.
---@field stdout? false|fun(chunk: string) `false` discards; (for `start`) a function receives output.
---@field stderr? false|fun(chunk: string)
---@field text? boolean
---@field detach? boolean (`start` only) Let the command outlive the work that started it.

---@class RexExecResult
---@field code integer Exit status, or -1 if a signal ended the command.
---@field signal? string
---@field stdout string
---@field stderr string
---@field timed_out boolean
---@field ok boolean `code` is 0 and the command didn't time out.

---@class RexExecHandle
---@field pid integer
local RexExecHandle = {}
---@param seconds? number
---@return RexExecResult? result
---@return string? err `"timeout"` if `seconds` pass first.
function RexExecHandle:wait(seconds) end
---@param data string
---@return boolean? ok
---@return string? err
function RexExecHandle:write(data) end
function RexExecHandle:close_stdin() end
---@param signal? string|integer Defaults to SIGTERM.
function RexExecHandle:kill(signal) end
---@return boolean
function RexExecHandle:running() end

---Runs a command and waits for it. No shell reads `argv`.
---@class RexExecApi
---@overload fun(argv: string[], opts?: RexExecOptions): RexExecResult?, string?
local RexExecApi = {}

---Starts a command without waiting.
---@param argv string[]
---@param opts? RexExecOptions
---@return RexExecHandle? handle
---@return string? err
function RexExecApi.start(argv, opts) end

---------------------------------------------------------------------------
-- Timers, JSON
---------------------------------------------------------------------------

---@class RexTimer
local RexTimer = {}
function RexTimer:cancel() end
---@return boolean
function RexTimer:active() end

---@class RexJsonApi
local RexJsonApi = {}
---@param value any
---@param opts? { indent?: boolean }
---@return string? text
---@return string? err
function RexJsonApi.encode(value, opts) end
---@param text string
---@return any value
---@return string? err
function RexJsonApi.decode(text) end

---------------------------------------------------------------------------
-- Other servers
---------------------------------------------------------------------------

---@class RexServerApi
---@field session RexSessionApi
---@field block RexBlockApi
---@field call fun(method: string, args?: table): table?, string?

---------------------------------------------------------------------------
-- The rex global
---------------------------------------------------------------------------

---@class rex
---@field session RexSessionApi
---@field block RexBlockApi
---@field client RexClientApi
---@field layout RexLayoutApi
---@field exec RexExecApi
---@field json RexJsonApi
---@field args? table<string, string> Script only: the script's arguments.
---@field session_id? string Script only.
---@field block_id? string Script only.
rex = {}

---Binds a key (`cmd+d`), sequence (`ctrl+a>c`) or mode key (`resize/left`)
---to an action by name, or to a Lua function (not allowed in a mode).
---@param key string
---@param action string|fun(ctx: RexContext, ev: RexKeyEvent): boolean?
---@param args? table
function rex.bind(key, action, args) end

---Removes bindings of a key (in this file and the client's defaults), a whole
---mode (`{ mode = name }`), or one binding from `rex.bindings`.
---@param key string|{ mode: string }|RexBinding
---@param target? string|function Limit removal to this action or function.
---@return integer removed
function rex.unbind(key, target) end

---Declares a mode and sets its options.
---@param name string
---@param options? { exclusive?: boolean }
function rex.mode(name, options) end

---@param filter? RexBindingFilter
---@return RexBinding[]
function rex.bindings(filter) end

---@return RexModeInfo[]
function rex.modes() end

---Defines an action.
---@param def RexActionDef
function rex.action(def) end

---Runs an action and returns its result, or `nil` and an error message.
---@param name string
---@param args? table
---@return any result
---@return string? err
function rex.invoke(name, args) end

---Calls any server method by its full name, such as `session.list`.
---@param method string
---@param args? table
---@return table? result
---@return string? err
function rex.call(method, args) end

---Declares another Rex server. Configuration file only.
---@param def RexHostDef
function rex.host(def) end

---@return string[]
function rex.servers() end

---@param label string
---@return RexServerApi
function rex.server(label) end

---Script only: calls `fn(ctx, ev)` each time `event` happens.
---@param event string
---@param fn fun(ctx: RexContext, ev: table)
function rex.on(event, fn) end

---Script only: blocks until `event` happens.
---@param event string
---@param filter? table|fun(ev: table, ctx: RexContext): boolean
---@param timeout? number
---@return table? ev
---@return RexContext|string|nil ctx_or_timeout
function rex.wait(event, filter, timeout) end

---Script only.
---@param seconds number
function rex.sleep(seconds) end

---Script only: ends the script, and `rex do` exits with `code`.
---@param code? integer
function rex.stop(code) end

---Script only.
---@param seconds number
---@param fn fun(ctx: RexContext)
---@return RexTimer
function rex.after(seconds, fn) end

---Script only.
---@param seconds number
---@param fn fun(ctx: RexContext)
---@return RexTimer
function rex.every(seconds, fn) end

---@param level_or_message string `debug`, `info`, `warn` or `error`, or the message.
---@param message? string
function rex.log(level_or_message, message) end
