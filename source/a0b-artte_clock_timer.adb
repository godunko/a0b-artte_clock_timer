--
--  Copyright (C) 2026, Vadim Godunko
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with Ada.Real_Time.Timing_Events;

pragma Warnings
  (Off, """System.Tasking.Protected_Objects"" is an internal GNAT unit");
with System.Tasking.Protected_Objects;

with A0B.ARTTE_Clock_Timer_Internals;
with A0B.Timer.Internals;
with A0B.Types;

package body A0B.ARTTE_Clock_Timer is

   --  package Protected_Objects renames System.Tasking.Protected_Objects;

   protected Internal
     with Interrupt_Priority => System.Interrupt_Priority'Last
   is

      procedure On_Timer
        (Event : in out Ada.Real_Time.Timing_Events.Timing_Event);

   end Internal;

   procedure Internal_Enter_Critical_Section;

   procedure Internal_Leave_Critical_Section;

   Lock  : aliased System.Tasking.Protected_Objects.Protection;
   Timer : Ada.Real_Time.Timing_Events.Timing_Event;

   --------------
   -- Internal --
   --------------

   protected body Internal is

      --------------
      -- On_Timer --
      --------------

      procedure On_Timer
        (Event : in out Ada.Real_Time.Timing_Events.Timing_Event
           with Unreferenced) is
      begin
         A0B.Timer.Internals.On_Tick;
      end On_Timer;

   end Internal;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize is
   begin
      System.Tasking.Protected_Objects.Initialize_Protection
        (Lock'Access, System.Interrupt_Priority'Last);

      A0B.ARTTE_Clock_Timer_Internals.Enter_Critical_Section :=
        Internal_Enter_Critical_Section'Access;
      A0B.ARTTE_Clock_Timer_Internals.Leave_Critical_Section :=
        Internal_Leave_Critical_Section'Access;
      A0B.ARTTE_Clock_Timer_Internals.Clock := Internal_Clock'Access;
      A0B.ARTTE_Clock_Timer_Internals.Request_Tick :=
        Internal_Request_Tick'Access;
      A0B.ARTTE_Clock_Timer_Internals.Set_Next := Internal_Set_Next'Access;

      A0B.Timer.Internals.Initialize;
   end Initialize;

   --------------------
   -- Internal_Clock --
   --------------------

   function Internal_Clock return A0B.Time.Monotonic_Time is
      use type A0B.Types.Unsigned_64;

      Seconds     : Ada.Real_Time.Seconds_Count;
      Sub_Seconds : Ada.Real_Time.Time_Span;
      Fraction    : A0B.Time.Time_Span;

   begin
      Ada.Real_Time.Split (Ada.Real_Time.Clock, Seconds, Sub_Seconds);
      Fraction := A0B.Time.To_Time_Span
        (A0B.Time.Duration (Ada.Real_Time.To_Duration (Sub_Seconds)));

      return A0B.Time.To_Monotonic_Time
        (A0B.Types.Unsigned_64 (Seconds) * 1_000_000_000
           + A0B.Types.Unsigned_64 (A0B.Time.To_Nanoseconds (Fraction)));
   end Internal_Clock;

   -------------------------------------
   -- Internal_Enter_Critical_Section --
   -------------------------------------

   procedure Internal_Enter_Critical_Section is
   begin
      System.Tasking.Protected_Objects.Lock (Lock'Access);
   end Internal_Enter_Critical_Section;

   -------------------------------------
   -- Internal_Leave_Critical_Section --
   -------------------------------------

   procedure Internal_Leave_Critical_Section is
   begin
      System.Tasking.Protected_Objects.Unlock (Lock'Access);
   end Internal_Leave_Critical_Section;

   ---------------------------
   -- Internal_Request_Tick --
   ---------------------------

   procedure Internal_Request_Tick is
   begin
      Ada.Real_Time.Timing_Events.Set_Handler
        (Event   => Timer,
         At_Time => Ada.Real_Time.Clock,
         Handler => Internal.On_Timer'Access);
   end Internal_Request_Tick;

   -----------------------
   -- Internal_Set_Next --
   -----------------------

   procedure Internal_Set_Next
     (Span    : A0B.Time.Time_Span;
      Success : out Boolean)
   is
      use type Ada.Real_Time.Time;
      use type Ada.Real_Time.Time_Span;
      use type A0B.Types.Integer_64;

      Nanoseconds : constant A0B.Types.Integer_64 :=
        A0B.Time.To_Nanoseconds (Span);
      Seconds     : A0B.Types.Integer_64;
      Step        : Ada.Real_Time.Time_Span := Ada.Real_Time.Seconds (1);
      Now         : Ada.Real_Time.Time;
      Interval    : Ada.Real_Time.Time_Span;
      Deadline    : Ada.Real_Time.Time;

   begin
      Success := False;

      if Nanoseconds <= 0 then
         return;
      end if;

      --  Build the span in seconds and nanoseconds without assuming the
      --  duration of a runtime tick or narrowing seconds to Integer. Saturate
      --  if the runtime's span range is smaller than the A0B span range.

      Seconds := Nanoseconds / 1_000_000_000;
      Interval := Ada.Real_Time.Nanoseconds
        (Integer (Nanoseconds rem 1_000_000_000));

      while Seconds /= 0 loop
         if Seconds rem 2 /= 0 then
            if Interval > Ada.Real_Time.Time_Span_Last - Step then
               Interval := Ada.Real_Time.Time_Span_Last;

               exit;
            end if;

            Interval := Interval + Step;
         end if;

         Seconds := Seconds / 2;

         exit when Seconds = 0;

         if Step > Ada.Real_Time.Time_Span_Last - Step then
            Interval := Ada.Real_Time.Time_Span_Last;

            exit;
         end if;

         Step := Step + Step;
      end loop;

      if Interval <= Ada.Real_Time.Time_Span_Zero then
         return;
      end if;

      Now := Ada.Real_Time.Clock;

      if Now > Ada.Real_Time.Time_Last - Interval then
         Deadline := Ada.Real_Time.Time_Last;

      else
         Deadline := Now + Interval;
      end if;

      --  Set_Handler also replaces an event armed by Request_Tick from a
      --  callback during On_Tick.

      Ada.Real_Time.Timing_Events.Set_Handler
        (Event   => Timer,
         At_Time => Deadline,
         Handler => Internal.On_Timer'Access);

      Success := True;
   end Internal_Set_Next;

end A0B.ARTTE_Clock_Timer;