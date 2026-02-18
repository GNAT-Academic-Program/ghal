pragma Ada_2022;
pragma SPARK_Mode (On);

with Net_HAL_Types; use Net_HAL_Types;
with MDIO_HAL;

package PHY_HAL is

   use type MDIO_HAL.Mdio_State;

   subtype Phy_Address is MDIO_HAL.Phy_Address;

   type Phy_State is (Uninitialized, Ready, Configured);

   type Phy_Config is record
      Autoneg : Boolean := True;
      Speed   : Speed_Kind := S100M;
      Duplex  : Duplex_Kind := Full;
   end record
   with
     Predicate => (Autoneg or else Speed in Speed_Kind'Range);

   type Phy_Device is limited private
     with Default_Initial_Condition => (State_Of (Phy_Device) = Uninitialized);

   function State_Of (Dev : Phy_Device) return Phy_State
     with Ghost, Global => null;

   procedure Initialize
     (Dev      : in out Phy_Device;
      Bus      : in out MDIO_HAL.Mdio_Device;
      Addr     : Phy_Address;
      Result   : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Uninitialized
              and then MDIO_HAL.State_Of (Bus) = MDIO_HAL.Ready,
     Post   =>
       (if Success (Result) then State_Of (Dev) = Ready
        else State_Of (Dev) = Uninitialized);

   procedure Reset
     (Dev      : in out Phy_Device;
      Bus      : in out MDIO_HAL.Mdio_Device;
      Result   : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) in Ready | Configured
              and then MDIO_HAL.State_Of (Bus) = MDIO_HAL.Ready,
     Post   =>
       (if Success (Result) then State_Of (Dev) = Ready);

   procedure Configure
     (Dev      : in out Phy_Device;
      Bus      : in out MDIO_HAL.Mdio_Device;
      Cfg      : Phy_Config;
      Result   : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Ready
              and then MDIO_HAL.State_Of (Bus) = MDIO_HAL.Ready,
     Post   =>
       (if Success (Result) then State_Of (Dev) = Configured
        else State_Of (Dev) = Ready);

   procedure Get_Link_State
     (Dev      : in out Phy_Device;
      Bus      : in out MDIO_HAL.Mdio_Device;
      State    : out Link_State;
      Result   : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) in Ready | Configured
              and then MDIO_HAL.State_Of (Bus) = MDIO_HAL.Ready,
     Post   =>
       (if Success (Result) then
           (State.Link in Link_State_Kind'Range
            and State.Speed in Speed_Kind'Range
            and State.Duplex in Duplex_Kind'Range));

private
   type Phy_Device is limited record
      null;
   end record;

end PHY_HAL;
