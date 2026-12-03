<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head><title>Phân xử khiếu nại - Admin</title></head>
<body>
<div style="max-width: 1200px; margin: 24px auto;">
    <h2>Danh sách khiếu nại toàn sàn</h2>
    <table border="1" cellpadding="10" cellspacing="0" width="100%" style="border-collapse: collapse;">
        <thead>
            <tr>
                <th>Đơn / Giá trị</th>
                <th>Shop & Buyer</th>
                <th>Khiếu nại của Buyer</th>
                <th>Giải trình của Seller</th>
                <th>Phán quyết Admin</th>
            </tr>
        </thead>
        <tbody>
        <c:forEach var="d" items="${disputes}">
            <tr>
                <td>#${d.orderId}<br><fmt:formatNumber value="${d.orderAmount}" type="number"/> đ</td>
                <td>Shop: <strong>${d.shopName}</strong><br>Buyer: ${d.buyerName}</td>
                <td>
                    <strong>${d.reason}</strong>: ${d.description}
                    <c:if test="${not empty d.evidenceUrl}">
                        <br><a href="${pageContext.request.contextPath}/${d.evidenceUrl}" target="_blank">[Xem ảnh bằng chứng]</a>
                    </c:if>
                </td>
                <td>${empty d.sellerReply ? '<em>Shop chưa phản hồi</em>' : d.sellerReply}</td>
                <td>
                    <c:choose>
                        <c:when test="${d.status == 'open' || d.status == 'seller_replied'}">
                            <form action="${pageContext.request.contextPath}/dispute" method="post">
                                <input type="hidden" name="action" value="resolve">
                                <input type="hidden" name="disputeId" value="${d.id}">
                                <input type="text" name="adminNote" required placeholder="Ghi chú lý do phán quyết..." style="width:100%; margin-bottom:6px;">
                                <button type="submit" name="decision" value="refund" style="background:#2e7d32; color:#fff; border:none; padding:5px 10px; cursor:pointer;">Hoàn tiền Buyer</button>
                                <button type="submit" name="decision" value="reject" style="background:#c62828; color:#fff; border:none; padding:5px 10px; cursor:pointer;">Từ chối</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <strong>${d.status == 'resolved_refund' ? 'Đã hoàn tiền' : 'Đã từ chối'}</strong><br>
                            <small>${d.adminNote}</small>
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
