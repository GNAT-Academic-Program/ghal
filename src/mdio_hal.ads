pragma Ada_2022;
pragma SPARK_Mode (On);

with Net_HAL_Types; use Net_HAL_Types;

package MDIO_HAL is

   subtype Phy_Address is Natural range 0 .. 31;
   subtype Phy_Reg     is Natural range 0 .. 31;
   subtype Reg_Value   is Natural range 0 .. 16#FFFF#;

   type Mdio_State is (Uninitialized, Ready);

   type Mdio_Device is limited private
     with Default_Initial_Condition => (State_Of (Mdio_Device) = Uninitialized);

   function State_Of (Dev : Mdio_Device) return Mdio_State
     with Ghost, Global => null;

   procedure Initialize (Dev : in out Mdio_Device; Result : out Status)
     with
       Global => null,
       Pre    => State_Of (Dev) = Uninitialized,
       Post   =>
         (if Success (Result) then State_Of (Dev) = Ready
          else State_Of (Dev) = Uninitialized);

   procedure Read_Register
     (Dev      : in out Mdio_Device;
      Phy      : Phy_Address;
      Reg      : Phy_Reg;
      Value    : out Reg_Value;
      Result   : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Ready,
     Post   =>
       (if Success (Result) then Value in Reg_Value'Range);

   procedure Write_Register
     (Dev      : in out Mdio_Device;
      Phy      : Phy_Address;
      Reg      : Phy_Reg;
      Value    : Reg_Value;
      Result   : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Ready;

private
   type Mdio_Device is limited record
      null;
   end record;

end MDIO_HAL;
