%% =====================================================================
%% Licensed under the Apache License, Version 2.0 (the "License"); you may
%% not use this file except in compliance with the License. You may obtain
%% a copy of the License at <http://www.apache.org/licenses/LICENSE-2.0>
%%
%% Unless required by applicable law or agreed to in writing, software
%% distributed under the License is distributed on an "AS IS" BASIS,
%% WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
%% See the License for the specific language governing permissions and
%% limitations under the License.
%%
%% Alternatively, you may use this file under the terms of the GNU Lesser
%% General Public License (the "LGPL") as published by the Free Software
%% Foundation; either version 2.1, or (at your option) any later version.
%% If you wish to allow use of your version of this file only under the
%% terms of the LGPL, you should delete the provisions above and replace
%% them with the notice and other provisions required by the LGPL; see
%% <http://www.gnu.org/licenses/>. If you do not delete the provisions
%% above, a recipient may use your version of this file under the terms of
%% either the Apache License or the LGPL.
%%
%% @private
%% @copyright 2001-2003 Richard Carlsson; Ericsson AB 2009-2025
%% @author Richard Carlsson <carlsson.richard@gmail.com>
%% @see edoc
%% @end
%% =====================================================================

%% @doc EDoc verbosity/error reporting.

-module(edoc_report).

%% Avoid warning for local functions error/{1,2,3} clashing with autoimported BIF.
-compile({no_auto_import, [error/1, error/2, error/3]}).
-export([error/3,
	 report/2,
	 report/3,
	 report/4,
	 warning/2,
	 warning/3,
	 warning/4]).

-include("edoc.hrl").

-type line() :: non_neg_integer().
-type column() :: pos_integer().
-type pos() :: line() | {line(), column()}.
-type part() :: module | footer |  header | {atom(), arity()}.
-type where() :: file:filename() | {file:filename(), part()}.

-doc """
Prints a report to standard output. `What` can be either a plain string
as in report/3, or a tuple `{Format, Args}`.
""".
-spec error(pos(), where(), string() | {string(), [term()]}) -> ok.
error(Pos, Where, What) when is_list(What) ->
    report(Pos, Where, What, []);
error(Pos, Where, {Format, Args}) when is_list(Format) ->
    report(Pos, Where, Format, Args).

-spec warning(string(), [term()]) -> ok.
warning(Format, Args) ->
    warning("", Format, Args).

-spec warning(where(), string(), [term()]) -> ok.
warning(Where, Format, Args) ->
    warning(0, Where, Format, Args).

-doc "Prints a report prefixed with `Warning:` to standard output.".
-spec warning(pos(), where(), string(), [term()]) -> ok.
warning(Pos, Where, Format, Args) ->
    report(Pos, Where, "Warning: " ++ Format, Args).

-spec report(string(), [term()]) -> ok.
report(Format, Args) ->
    report("", Format, Args).

-spec report(where(), string(), [term()]) -> ok.
report(Where, Format, Args) ->
    report(0, Where, Format, Args).

-doc "Prints a report to standard output.".
-spec report(pos(), where(), string(), [term()]) -> ok.
report(Pos, Where, Format, Args) ->
    Message = io_lib:fwrite(Format, Args),
    io:put_chars([where_to_string(Where, Pos), Message, where_extra(Where)]),
    io:nl().

-spec where_to_string(where(), pos()) -> unicode:chardata().
where_to_string({File, _Extra}, Pos) ->
    where_to_string(File, Pos);
where_to_string("", _) ->
    io_lib:fwrite("~ts: ", [?APPLICATION]);
where_to_string(File, Line) when is_integer(Line), Line > 0 ->
    io_lib:fwrite("~ts:~w: ", [File, Line]);
where_to_string(File, {Line, Column}) when is_integer(Column), Column >= 0, is_integer(Line), Line > 0 ->
    io_lib:fwrite("~ts:~w:~w: ", [File, Line, Column]);
where_to_string(File, _) ->
    io_lib:fwrite("~ts: ", [File]).

-spec where_extra(where()) -> unicode:chardata().
where_extra({_, module}) ->
    ", in module header";
where_extra({_, footer}) ->
    ", in module footer";
where_extra({_, header}) ->
    ", in header file";
where_extra({_, {F, A}}) ->
    io_lib:fwrite(", in function ~ts/~w", [F, A]);
where_extra(_) ->
    "".
