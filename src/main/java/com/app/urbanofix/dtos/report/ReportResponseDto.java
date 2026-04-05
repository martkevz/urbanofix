package com.app.urbanofix.dtos.report;

import java.time.OffsetDateTime;
import java.util.UUID;

import com.app.urbanofix.Models.Enums.ReportState;
import com.app.urbanofix.Models.Enums.Severity;
import com.app.urbanofix.dtos.category.CategorySimpleDto;
import com.app.urbanofix.dtos.user.UserSimpleDto;
import com.app.urbanofix.dtos.zone.GeometryDto;
import com.app.urbanofix.dtos.zone.ZoneSimpleDto;

import lombok.Data;

@Data
public class ReportResponseDto {
    private UUID id;
    private String title;
    private String description;
    private CategorySimpleDto categoryId;
    private ZoneSimpleDto zoneId;
    
    private UserSimpleDto reporter; 
    
    private ReportState state;
    private Severity severity;
    private Integer priority;

    private OffsetDateTime occurredAt;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
    
    private GeometryDto geom;
    private String locationText;

}
