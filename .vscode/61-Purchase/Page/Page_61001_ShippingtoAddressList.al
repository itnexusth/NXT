
//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
page 61001 "NXT Shipping to Address List"
{
    CardPageID = "NXT Shipping to Address Card";
    Editable = false;
    PageType = List;
    SourceTable = "NXT Shipping to Address";
    UsageCategory = Lists;
    ApplicationArea = all;

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                ShowCaption = false;
                //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
                field("Code"; Rec."NXT Code")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies a ship-to address code.';
                }
                field(Name; Rec."NXT Name")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the name associated with the ship-to address.';
                }
                field(Address; Rec."NXT Address")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the ship-to address.';
                    Visible = false;
                }
                field("Address 2"; Rec."NXT Address 2")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies additional address information.';
                    Visible = false;
                }
                field("Post Code"; Rec."NXT Post Code")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the postal code.';
                    Visible = false;
                }
                field(City; Rec."NXT City")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the city the items are being shipped to.';
                }
                field("Country/Region Code"; Rec."NXT Country/Region Code")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the country/region of the address.';
                    Visible = false;
                }
                field("Phone No."; Rec."NXT Phone No.")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the recipient''s telephone number.';
                    Visible = false;
                }
                field("Fax No."; Rec."NXT Fax No.")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the recipient''s fax number.';
                    Visible = false;
                }
                field(Contact; Rec."NXT Contact")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the name of the person you contact about orders shipped to this address.';
                    Visible = false;
                }
                field("Salesperson Code"; Rec."NXT Salesperson Code")
                {
                    ApplicationArea = Suite;
                    ToolTip = 'Specifies a code for the salesperson who normally handles this customer''s recipient.';
                    Visible = false;
                }
                field("Location Code"; Rec."NXT Location Code")
                {
                    ApplicationArea = Location;
                    ToolTip = 'Specifies the location code to be used for the recipient.';
                }
                //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
            }
        }
    }
}
            //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021