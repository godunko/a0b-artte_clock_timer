--
--  Copyright (C) 2026, Vadim Godunko
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

private with A0B.Time;

package A0B.ARTTE_Clock_Timer is

   --  Requires a GNAT runtime providing Ada.Real_Time.Timing_Events and
   --  System.Tasking.Protected_Objects for queue locking.

   procedure Initialize;
   --  Call once before using A0B.Time.Clock or A0B.Timer.
   --  Callbacks run in a timing-event protected action and must not block.

private

   function Internal_Clock return A0B.Time.Monotonic_Time;

   procedure Internal_Request_Tick;

   procedure Internal_Set_Next
     (Span    : A0B.Time.Time_Span;
      Success : out Boolean);

end A0B.ARTTE_Clock_Timer;
