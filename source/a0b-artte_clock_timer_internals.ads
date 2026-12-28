--
--  Copyright (C) 2026, Vadim Godunko
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with A0B.Time;

package A0B.ARTTE_Clock_Timer_Internals
  with Preelaborate
is

   --  A0B.Time.Clock and A0B.Timer are preelaborated, while Timing_Events
   --  requires elaboration. Initialize installs these implementation hooks.

   type Clock_Handler is access function return A0B.Time.Monotonic_Time;

   type Critical_Section_Handler is access procedure;

   type Request_Tick_Handler is access procedure;

   type Set_Next_Handler is access procedure
     (Span    : A0B.Time.Time_Span;
      Success : out Boolean);

   Enter_Critical_Section : Critical_Section_Handler;
   Leave_Critical_Section : Critical_Section_Handler;

   Clock        : Clock_Handler;
   Request_Tick : Request_Tick_Handler;
   Set_Next     : Set_Next_Handler;

end A0B.ARTTE_Clock_Timer_Internals;
