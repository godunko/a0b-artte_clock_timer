--
--  Copyright (C) 2026, Vadim Godunko
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with A0B.ARTTE_Clock_Timer_Internals;

separate (A0B.Timer)
package body Platform is

   ----------------------------
   -- Enter_Critical_Section --
   ----------------------------

   procedure Enter_Critical_Section is
   begin
      A0B.ARTTE_Clock_Timer_Internals.Enter_Critical_Section.all;
   end Enter_Critical_Section;

   ----------------------------
   -- Leave_Critical_Section --
   ----------------------------

   procedure Leave_Critical_Section is
   begin
      A0B.ARTTE_Clock_Timer_Internals.Leave_Critical_Section.all;
   end Leave_Critical_Section;

   ------------------
   -- Request_Tick --
   ------------------

   procedure Request_Tick is
   begin
      A0B.ARTTE_Clock_Timer_Internals.Request_Tick.all;
   end Request_Tick;

   --------------
   -- Set_Next --
   --------------

   procedure Set_Next
     (Span    : A0B.Time.Time_Span;
      Success : out Boolean) is
   begin
      A0B.ARTTE_Clock_Timer_Internals.Set_Next.all (Span, Success);
   end Set_Next;

end Platform;
