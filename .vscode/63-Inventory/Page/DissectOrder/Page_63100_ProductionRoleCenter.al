page 63100 "NXT Production Role Center"
{
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
            part(NXTProductionActivities; "NXT Production Activities")
            {
                ApplicationArea = Basic, Suite;
            }
        }
    }

    actions
    {
        area(Sections)
        {

            group("Purchase")
            {
                action("Purchase Requisition")
                {
                    ApplicationArea = All;
                    Caption = 'Purchase Requisition';
                    Image = List;
                    RunObject = page "BWK Purchase Requisition List";
                }
            }

            group("Production Order")
            {
                action("Dissect Order")
                {
                    ApplicationArea = All;
                    Image = List;
                    RunObject = page "NXT Dissect Order List";
                }

                action("Assembly Order")
                {
                    ApplicationArea = All;
                    Image = AssemblyOrder;
                    RunObject = page "Assembly Orders";
                }

                //Customize BW.WW LEK Wannarat 13-12-2024 ASB2412-0189
                action("Transfer Order")
                {
                    ApplicationArea = All;
                    Image = TransferOrder;
                    RunObject = page "Transfer Orders";
                }
                //Customize BW.WW LEK Wannarat 13-12-2024 ASB2412-0189
            }

            group("Production History")
            {
                Caption = 'History';

                action("Posted Assembly Orders")
                {
                    ApplicationArea = All;
                    Image = AssemblyOrder;
                    RunObject = page "Posted Assembly Orders";
                }
                //Customize BW.WW LEK Wannarat 13-12-2024 ASB2412-0189
                action("Posted Dissect Order")
                {
                    ApplicationArea = All;
                    Image = List;
                    RunObject = page "NXT Posted Dissect Order List";
                }
                //Customize BW.WW LEK Wannarat 13-12-2024 ASB2412-0189

            }
            group("BWK QC")
            {
                Caption = 'QC';
                action("BWK Quality Order")
                {
                    Caption = 'Quality Order';
                    ApplicationArea = all;
                    RunObject = page "BWK Quality Orders List";
                }
                action("BWK Lot No. Information")
                {
                    Caption = 'Lot No. Information';
                    ApplicationArea = all;
                    RunObject = page "Lot No. Information List";
                }
                group("BWK Master")
                {
                    Caption = 'Master';
                    action("BWK QC Unit")
                    {
                        Caption = 'Unit';
                        ApplicationArea = all;
                        RunObject = page "BWK QC Unit";
                    }
                    action("BWK Test List")
                    {
                        Caption = 'Test List';
                        ApplicationArea = all;
                        RunObject = page "BWK Test List";
                    }
                    action("BWK Test Group")
                    {
                        Caption = 'Test Group';
                        ApplicationArea = all;
                        RunObject = page "BWK Test Group List";
                    }

                    action("BWK Test Variables List")
                    {
                        Caption = 'Test Variables';
                        ApplicationArea = all;
                        RunObject = page "BWK Test Variables List";
                    }
                    action("BWK Test Option List")
                    {
                        Caption = 'Test List Option';
                        ApplicationArea = all;
                        RunObject = page "BWK Test Option List";
                    }
                    action("BWK Item Sampling")
                    {
                        Caption = 'Item Sampling';
                        ApplicationArea = all;
                        RunObject = page "BWK Item Sampling List";
                    }

                }
            }

            group("Production Setup")
            {
                Caption = 'Setup';

                action("Item")
                {
                    ApplicationArea = All;
                    Caption = 'Item';
                    Image = Vendor;
                    RunObject = page "Item List";
                }

                action("Inventory Setup")
                {
                    ApplicationArea = All;
                    Caption = 'Inventory Setup';
                    Image = Vendor;
                    RunObject = page "Inventory Setup";
                }

            }


            group("Production Report")
            {
                Caption = 'Report';

                group("BWK Report Not Show Cost")
                {
                    Caption = 'Not Show Cost';
                    action("BWK Stock Movement")
                    {
                        Caption = 'Stock Movement';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock Movement";
                    }
                    action("BWK Stock On Hand")
                    {
                        Caption = 'Stock On Hand';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock On Hand";
                    }

                    action("BWK Stock On Hand By Bin")
                    {
                        Caption = 'Stock On Hand By Bin';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock On Hand By Bin";
                    }

                    action("BWK Stock Non Movement")
                    {
                        Caption = 'Stock Non Movement';
                        ApplicationArea = all;
                        RunObject = report "BWK Stock Non Movement";
                    }

                }

                group("BWK Report Show Cost")
                {
                    Caption = 'Show Cost';
                    action("Inventory Valuation")
                    {
                        Caption = 'Inventory Valuation';
                        ApplicationArea = all;
                        RunObject = report "Inventory Valuation";
                    }

                    action("BWK Stock Card Cost")
                    {
                        Caption = 'Stock Card Cost';
                        ApplicationArea = all;
                        RunObject = report "BWK Report Stock Card Cost";
                    }

                }
                //Customize BW.WW LEK Wannarat 01-12-2024 ASB2411-0184
                action("NXT Yield% Dissect Report")
                {
                    ApplicationArea = all;
                    RunObject = report "NXT Yield% Dissect Report";
                }
                //Customize BW.WW LEK Wannarat 01-12-2024 ASB2411-0184
                action("NXT Assembly Packing-List")
                {
                    ApplicationArea = all;
                    RunObject = Report "NXT Assembly Packing-List";
                }
                /// //Customize BW.WW LEK Wannarat 19-12-2024 
                action("NXT PD Management-Dissect")
                {
                    Caption = 'NXT Dissect-PD Management Daily Report_Slice Meat';
                    ApplicationArea = all;
                    RunObject = Report "NXT PD Management-Dissect";
                }
                action("NXT PD Management-Assembly")
                {
                    Caption = 'NXT Assembly-PD Management Daily Report_Slice Meat';
                    ApplicationArea = all;
                    RunObject = Report "NXT PD Management-Assembly";
                }
                /// //Customize BW.WW LEK Wannarat 19-12-2024 
            }
        }
    }

    var
        myInt: Integer;
}