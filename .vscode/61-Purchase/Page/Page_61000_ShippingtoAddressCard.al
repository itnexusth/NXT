//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
page 61000 "NXT Shipping to Address Card"
{
    PageType = List;
    SourceTable = "NXT Shipping to Address";

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                group(Control3)
                {
                    ShowCaption = false;
                    //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
                    field("NXT Code"; Rec."NXT Code")
                    {
                        ApplicationArea = Basic, Suite;
                    }
                    field("NXT Name"; Rec."NXT Name")
                    {
                        ApplicationArea = Basic, Suite;
                    }
                    field("NXT Address"; Rec."NXT Address")
                    {
                        ApplicationArea = Basic, Suite;
                    }
                    field("NXT Address 2"; Rec."NXT Address 2")
                    {
                        ApplicationArea = Basic, Suite;
                    }
                    field("NXT City"; Rec."NXT City")
                    {
                        ApplicationArea = Basic, Suite;
                    }
                    group(Control13)
                    {
                        ShowCaption = false;
                        Visible = IsCountyVisible;
                        field("NXT County"; Rec."NXT County")
                        {
                            ApplicationArea = Basic, Suite;
                        }
                    }
                    field("NXT Post Code"; Rec."NXT Post Code")
                    {
                        ApplicationArea = Basic, Suite;
                    }
                    field("NXT Country/Region Code"; Rec."NXT Country/Region Code")
                    {
                        ApplicationArea = Basic, Suite;

                        trigger OnValidate()
                        begin
                            IsCountyVisible := FormatAddress.UseCounty(Rec."NXT Country/Region Code");
                        end;
                    }
                }
                field("NXT Phone No."; Rec."NXT Phone No.")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                }
                field("NXT Contact"; Rec."NXT Contact")
                {
                    ApplicationArea = Basic, Suite;
                }
                field("NXT Fax No."; Rec."NXT Fax No.")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                }
                field("NXT E-Mail"; Rec."NXT E-Mail")
                {
                    ApplicationArea = Basic, Suite;
                    ExtendedDatatype = EMail;
                    Importance = Additional;
                }
                field("NXT Salesperson Code"; Rec."NXT Salesperson Code")
                {
                    ApplicationArea = Suite;
                    Importance = Additional;
                    Visible = false;
                }
                field("NXT Location Code"; Rec."NXT Location Code")
                {
                    ApplicationArea = Location;
                }
                field("NXT Shipment Method Code"; Rec."NXT Shipment Method Code")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                }
                field("NXT Shipping Agent Code"; Rec."NXT Shipping Agent Code")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                }
                field("NXT Shipping Agent Service Code"; Rec."NXT Shipping Agent Service Code")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                }
                field("NXT Service Zone Code"; Rec."NXT Service Zone Code")
                {
                    ApplicationArea = Service;
                }
                field("NXT Last Date Modified"; Rec."NXT Last Date Modified")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                }
                //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        IsCountyVisible := FormatAddress.UseCounty(Rec."NXT Country/Region Code");
    end;

    trigger OnAfterGetRecord()
    begin
        IsCountyVisible := FormatAddress.UseCounty(Rec."NXT Country/Region Code");
    end;

    trigger OnOpenPage()
    begin
        IsCountyVisible := FormatAddress.UseCounty(Rec."NXT Country/Region Code");
    end;

    var
        FormatAddress: Codeunit "Format Address";
        IsCountyVisible: Boolean;

        ShowMapLbl: Label 'Show on Map';

    [IntegrationEvent(false, false)]
    local procedure OnAfterOnNewRecord(var Customer: Record Customer; var ShipToAddress: Record "Ship-to Address")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeOnNewRecord(var Customer: Record Customer; var IsHandled: Boolean; var ShipToAddress: Record "Ship-to Address")
    begin
    end;
}
            //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021