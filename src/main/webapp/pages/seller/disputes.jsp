<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head><title>Quản lý khiếu nại - Seller</title></head>
<body>
<div style="max-width: 1100px; margin: 24px auto;">
    <h2>Khiếu nại từ khách hàng</h2>
    <table border="1" cellpadding="10" cellspacing="0" width="100%" style="border-collapse: collapse;">
        <thead>
            <tr>
                <th>Đơn hàng</th>
                <th>Khách hàng</th>
                <th>Lý do & Mô tả</th>
                <th>Ảnh minh chứng</th>
                <th>Trạng thái / Phản hồi của Shop</th>
            </tr>
        </thead>
        <tbody>
        <c:forEach var="d" items="${disputes}">
            <tr>
                <td>#${d.orderId}</td>
                <td>${d.buyerName}</td>
                <td>
                    <strong>${d.reason}</strong><br>
                    <span>${d.description}</span>
                </td>
                <td>
                    <c:if test="${not empty d.evidenceUrl}">
                        <a href="${pageContext.request.contextPath}/${d.evidenceUrl}" target="_blank">Xem ảnh</a>
                    </c:if>
                </td>
                <td>
                    <c:choose>
                        <c:when test="${d.status == 'open'}">
                            <form action="${pageContext.request.contextPath}/dispute" method="post">
                                <input type="hidden" name="action" value="reply">
                                <input type="hidden" name="disputeId" value="${d.id}">
                                <textarea name="sellerReply" rows="2" required placeholder="Nhập giải trình gửi Admin & Khách..." style="width:100%;"></textarea>
                                <button type="submit" style="margin-top:6px;">Gửi giải trình</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div><strong>Giải trình:</strong> ${d.sellerReply}</div>
                            <div><strong>Kết quả:</strong> ${d.status}</div>
                            <c:if test="${not empty d.adminNote}"><div><em>Admin: ${d.adminNote}</em></div></c:if>
                        </c:otherwise>
                    </c:choose>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>
</body>
</html>
