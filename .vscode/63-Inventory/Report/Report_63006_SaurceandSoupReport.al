
report 63006 "NXT Saurce and Soup Report"
{
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63006_SaurceandSoupReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;


    dataset
    {
        dataitem("Assembly Header"; "Assembly Header")
        {
            DataItemTableView = where("NXT Production Type" = filter("Sauce and Soup"));
            column(No_; "No.") { }
            column(Description; Description) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(NXT_Soup_Weight_After_Boiling_kg_; "NXT Soup Weight After Boiling(Kg)") { }
            column(NXT_Soup_Yield_After_Boiling___; "NXT Soup Yield After Boiling(%)") { }
            column(NXT_Soup_Cost_After_Boiling_B_kg_; "NXT Soup Cost After Boiling(B/kg)") { }
            column(NXT_Soup_Weight_After_Packing_kg_; "NXT Soup Total Weight Before Packing(Kg)") { }
            column(NXT_Soup_Yield_After_Packing___; "NXT Soup Yield Before Packing(%)") { }
            column(NXT_Soup_Cost_After_Packing; "NXT Soup Cost Before Packing") { }
            column(NXT_Soup_Amount_Per_Pack_kg_; "NXT Soup Amount Per Pack(Kg)") { }
            column(NXT_Soup_Finish_Goods_pack_; "NXT Soup Finish Goods After Packing(Pack)") { }
            column(NXT_Soup_Average_Weight_par_Pack; "NXT Soup Average Weight par Pack") { }
            column(NXT_Soup_Packing_Yield___; "NXT Soup Finish Goods Yield After Packing(%)") { }
            column(NXT_Soup_Cost_Per_Pack; "NXT Soup Cost After Packing") { }
            column(NXT_Material_Cost_B_kg_; "NXT Material Cost(B/kg)") { }

            dataitem("Assembly Line RM"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document type", "Document No.", "Line No.") where(Type = filter(Item));
                column(RM_Material; Description) { }
                column(RM_MaterialNo_; "No.") { }
                column(RM_Unit_Cost; "Unit Cost") { }
                column(RM_Cost_Amount; "NXT Material Cost") { }
                column(RM_Material_Weight_kg_; "NXT Material Weight(Kg)") { }
                column(RMLine_No_; "Line No.") { }
            }
            dataitem("Assembly Line Resource"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document type", "Document No.", "Line No.") where(Type = filter(Resource));
                column(Resource_Material; Description) { }
                column(Resource_MaterialNo_; "No.") { }
                column(Resource_Unit_Cost; "Unit Cost") { }
                column(LineNo; LineNo) { }
                column(ResourceLine_No_; "Line No.") { }

                trigger OnAfterGetRecord()
                var
                    myInt: Integer;
                begin
                    if "Assembly Line Resource".Description <> '' then
                        LineNo += 1;
                end;
            }
            trigger OnAfterGetRecord()
            var
                AssemblyOrderline: Record "Assembly Line";
            begin
                AssemblyOrderline.Reset();
                AssemblyOrderline.SetFilter("Document Type", '%1', "Assembly Header"."Document Type");
                AssemblyOrderline.SetFilter("Document No.", '%1', "Assembly Header"."No.");
                AssemblyOrderline.SetFilter(Type, '%1', AssemblyOrderline.Type::Resource);
                if AssemblyOrderline.FindFirst() then
                    CheckProduct := true;
            end;
        }

    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        CheckProduct: Boolean;
        LineNo: Integer;

}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297