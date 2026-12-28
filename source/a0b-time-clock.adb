--
--  Copyright (C) 2024-2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with A0B.ARTTE_Clock_Timer_Internals;

function A0B.Time.Clock return A0B.Time.Monotonic_Time is
begin
   return A0B.ARTTE_Clock_Timer_Internals.Clock.all;
end A0B.Time.Clock;
