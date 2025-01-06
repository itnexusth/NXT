//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
table 61000 "NXT Shipping to Address"
{
    DataClassification = ToBeClassified;

    fields
    {
        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
        field(1; "NXT Code"; Code[10])
        {
            NotBlank = true;
        }
        field(2; "NXT Name"; Text[100])
        {
        }
        field(3; "NXT Name 2"; Text[50])
        {
        }
        field(4; "NXT Address"; Text[100])
        {
        }
        field(5; "NXT Address 2"; Text[50])
        {
        }
        field(7; "NXT City"; Text[30])
        {
            TableRelation = if ("NXT Country/Region Code" = const('')) "Post Code".City
            else
            if ("NXT Country/Region Code" = filter(<> '')) "Post Code".City where("Country/Region Code" = field("NXT Country/Region Code"));
            ValidateTableRelation = false;

        }
        field(8; "NXT Contact"; Text[100])
        {
        }
        field(9; "NXT Phone No."; Text[30])
        {
            ExtendedDatatype = PhoneNo;
        }
        field(10; "NXT Telex No."; Text[30])
        {
        }
        field(29; "NXT Salesperson Code"; Code[20])
        {
            TableRelation = "Salesperson/Purchaser" where(Blocked = const(false));

            trigger OnValidate()
            begin
                ValidateSalesPersonCode();
            end;
        }
        field(30; "NXT Shipment Method Code"; Code[10])
        {
            TableRelation = "Shipment Method";
        }
        field(31; "NXT Shipping Agent Code"; Code[10])
        {
            AccessByPermission = TableData "Shipping Agent Services" = R;
            TableRelation = "Shipping Agent";

            trigger OnValidate()
            begin
                if "NXT Shipping Agent Code" <> xRec."NXT Shipping Agent Code" then
                    Validate("NXT Shipping Agent Service Code", '');
            end;
        }
        field(32; "NXT Place of Export"; Code[20])
        {
        }
        field(35; "NXT Country/Region Code"; Code[10])
        {
            TableRelation = "Country/Region";

            trigger OnValidate()
            begin
                PostCode.CheckClearPostCodeCityCounty("NXT City", "NXT Post Code", "NXT County", "NXT Country/Region Code", xRec."NXT Country/Region Code");
            end;
        }
        field(54; "NXT Last Date Modified"; Date)
        {
            Editable = false;
        }
        field(83; "NXT Location Code"; Code[10])
        {
            TableRelation = Location where("Use As In-Transit" = const(false));
        }
        field(84; "NXT Fax No."; Text[30])
        {
        }
        field(91; "NXT Post Code"; Code[20])
        {
            TableRelation = if ("NXT Country/Region Code" = const('')) "Post Code"
            else
            if ("NXT Country/Region Code" = filter(<> '')) "Post Code" where("Country/Region Code" = field("NXT Country/Region Code"));
            ValidateTableRelation = false;

            trigger OnLookup()
            begin

                PostCode.LookupPostCode("NXT City", "NXT Post Code", "NXT County", "NXT Country/Region Code");

            end;
        }
        field(92; "NXT County"; Text[30])
        {
        }
        field(102; "NXT E-Mail"; Text[80])
        {
            ExtendedDatatype = EMail;

            trigger OnValidate()
            begin
                ValidateEmail()
            end;
        }
        field(108; "NXT Tax Area Code"; Code[20])
        {
            TableRelation = "Tax Area";
        }
        field(109; "NXT Tax Liable"; Boolean)
        {
        }
        field(5792; "NXT Shipping Agent Service Code"; Code[10])
        {
            TableRelation = "Shipping Agent Services".Code where("Shipping Agent Code" = field("NXT Shipping Agent Code"));
        }
        field(5900; "NXT Service Zone Code"; Code[10])
        {
            TableRelation = "Service Zone";
        }
        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
    }

    keys
    {
        key(Key1; "NXT Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
        fieldgroup(DropDown; "NXT Code", "NXT Name", "NXT Address", "NXT Address 2")
        {
        }
        fieldgroup(Brick; "NXT Code", "NXT Name", "NXT Address", "NXT Address 2")
        {
        }
    }

    var
        Cust: Record Customer;
        PostCode: Record "Post Code";

        Text000: Label 'untitled';

    trigger OnInsert()
    begin
        "NXT Last Date Modified" := Today;
    end;

    trigger OnModify()
    begin
        "NXT Last Date Modified" := Today;
    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;


    local procedure ValidateEmail()
    var
        MailManagement: Codeunit "Mail Management";
        IsHandled: Boolean;
    begin
        MailManagement.ValidateEmailAddressField("NXT E-Mail");
    end;

    local procedure ValidateSalesPersonCode()
    var
        SalespersonPurchaser: Record "Salesperson/Purchaser";
    begin
        if "NXT Salesperson Code" = '' then
            exit;

        if not SalespersonPurchaser.Get("NXT Salesperson Code") then
            exit;

        if SalespersonPurchaser.VerifySalesPersonPurchaserPrivacyBlocked(SalespersonPurchaser) then
            Error(SalespersonPurchaser.GetPrivacyBlockedGenericText(SalespersonPurchaser, true))
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterLookupPostCode(var ShipToAddress: Record "Ship-to Address"; var PostCodeRec: Record "Post Code"; xShipToAddress: Record "Ship-to Address");
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterLookupCity(var ShipToAddress: Record "Ship-to Address"; var PostCodeRec: Record "Post Code"; xShipToAddress: Record "Ship-to Address");
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterValidateCity(var ShipToAddress: Record "Ship-to Address"; var PostCode: Record "Post Code");
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterValidatePostCode(var ShipToAddress: Record "Ship-to Address"; var PostCode: Record "Post Code");
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeLookupCity(var ShipToAddress: Record "Ship-to Address"; var PostCodeRec: Record "Post Code");
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeLookupPostCode(var ShipToAddress: Record "Ship-to Address"; var PostCodeRec: Record "Post Code");
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeValidateCity(var ShipToAddress: Record "Ship-to Address"; var PostCodeRec: Record "Post Code"; CurrentFieldNo: Integer; var IsHandled: Boolean);
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeValidateEmail(var ShiptoAddress: Record "Ship-to Address"; xShiptoAddress: Record "Ship-to Address"; var IsHandled: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeValidatePostCode(var ShipToAddress: Record "Ship-to Address"; var PostCodeRec: Record "Post Code"; CurrentFieldNo: Integer; var IsHandled: Boolean);
    begin
    end;

    procedure DisplayMap()
    var
        OnlineMapManagement: Codeunit "Online Map Management";
    begin
        OnlineMapManagement.MakeSelectionIfMapEnabled(Database::"Ship-to Address", GetPosition());
    end;
}
//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021