--  mac_hal.ads
pragma Ada_2022;
pragma SPARK_Mode (On);

with Net_HAL_Types; use Net_HAL_Types;

package MAC_HAL is

   type Mac_State is (Uninitialized, Ready, Started);

   type Capability is
     (Checksum_Offload_TX,
      Checksum_Offload_RX,
      VLAN_Tag_Insert,
      VLAN_Tag_Strip,
      Promiscuous_Mode,
      Multicast_Filter);

   type Capability_Set is array (Capability) of Boolean;

   type Mac_Config is record
      Mac : Mac_Address;
      MTU : Frame_Length := 1500;
   end record
   with
     Predicate =>
       (MTU in 68 .. 1500); -- conservative IPv4 minimum..typical MTU

   type Mac_Device is limited private
   with Default_Initial_Condition => (State_Of (Mac_Device) = Uninitialized);

   function State_Of (Dev : Mac_Device) return Mac_State
   with Ghost, Global => null;

   function Caps_Of (Dev : Mac_Device) return Capability_Set
   with Ghost, Global => null;

   --  Initialize MAC hardware and DMA rings etc.
   procedure Initialize
     (Dev : in out Mac_Device; Cfg : Mac_Config; Result : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Uninitialized,
     Post   =>
       (if Success (Result)
        then State_Of (Dev) = Ready
        else State_Of (Dev) = Uninitialized);

   --  Start/Stop
   procedure Start (Dev : in out Mac_Device; Result : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Ready,
     Post   =>
       (if Success (Result)
        then State_Of (Dev) = Started
        else State_Of (Dev) = Ready);

   procedure Stop (Dev : in out Mac_Device; Result : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Started,
     Post   =>
       (if Success (Result)
        then State_Of (Dev) = Ready
        else State_Of (Dev) = Started);

   --  Transmit a single Ethernet frame.
   procedure Transmit
     (Dev    : in out Mac_Device;
      Frame  : in Byte_Array;
      Length : Frame_Length;
      Result : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Started and then Length <= Frame'Length;

   --  Receive a single Ethernet frame into caller buffer.
   --  Returns Length_Actual = 0 if no frame available (Result=Ok).
   procedure Receive
     (Dev           : in out Mac_Device;
      Buffer        : in out Byte_Array;
      Capacity      : Frame_Length;
      Length_Actual : out Frame_Length;
      Result        : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) = Started and then Capacity <= Buffer'Length,
     Post   =>
       (if Success (Result) then (Length_Actual <= Capacity) else True);

   --  Optional: set filters / modes
   procedure Set_Promiscuous
     (Dev : in out Mac_Device; Enable : Boolean; Result : out Status)
   with
     Global => null,
     Pre    => State_Of (Dev) in Ready | Started,
     Post   =>
       (if not Caps_Of (Dev) (Promiscuous_Mode)
        then Result.Kind = Unsupported);

private
   type Mac_Device is limited record
      null;
   end record;

end MAC_HAL;
