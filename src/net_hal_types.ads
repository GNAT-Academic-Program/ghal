pragma Ada_2022;
pragma SPARK_Mode (On);

package Net_HAL_Types is

   type Byte is mod 2 ** 8;
   type Byte_Array is array (Positive range <>) of Byte;

   subtype Frame_Length is Natural range 0 .. 1536;

   type Mac_Address is array (1 .. 6) of Byte;

   type Status_Kind is (Ok, Busy, Timeout, Unsupported, Invalid_State, Invalid_Param, Io_Error);

   type Status is record
      Kind : Status_Kind := Ok;
   end record;

   function Success (S : Status) return Boolean
     with Ghost,
          Global => null,
          Post   => Success'Result = (S.Kind = Ok);

   type Link_State_Kind is (Link_Down, Link_Up);

   type Speed_Kind is (S10M, S100M, S1G);
   type Duplex_Kind is (Half, Full);

   type Link_State is record
      Link   : Link_State_Kind := Link_Down;
      Speed  : Speed_Kind      := S100M;
      Duplex : Duplex_Kind     := Full;
   end record;

end Net_HAL_Types;
