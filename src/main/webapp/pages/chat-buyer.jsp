<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="defaultAvatar" value="https://i.pravatar.cc/150?img=32"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Chat với Thợ - AuraCraft</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${ctx}/assets/css/style.css">
    <link rel="stylesheet" href="${ctx}/assets/css/header-footer.css">
    <link rel="stylesheet" href="${ctx}/assets/css/pages/styleChat.css">
    <style>
        .chat-unread { background:#e53935; color:#fff; border-radius:10px; font-size:11px;
                       min-width:18px; padding:1px 6px; text-align:center; margin-left:6px; }
        .chat-empty { color:#888; padding:16px; text-align:center; }
        .chat-search form { display:flex; align-items:center; width:100%; }
        .chat-search form input { flex:1; }
    </style>
</head>
<body>
    <div id="header-placeholder"></div>

    <main class="chat-page">
        <div class="container">
            <h1 style="margin-bottom: 20px; font-family: var(--font-title); color: var(--primary-blue);">Tin nhắn của tôi</h1>
            <div class="chat-layout">

                <!-- Danh sách hội thoại -->
                <aside class="chat-sidebar">
                    <div class="chat-search">
                        <form action="${ctx}/pages/chat-buyer" method="GET">
                            <i class="fa-solid fa-magnifying-glass"></i>
                            <input type="text" name="q" value="<c:out value='${param.q}'/>" placeholder="Tìm shop...">
                        </form>
                    </div>
                    <ul class="chat-list">
                        <c:forEach var="cv" items="${conversations}">
                            <c:choose>
                                <c:when test="${empty cv.shopAvatar}"><c:set var="cvImg" value="${defaultAvatar}"/></c:when>
                                <c:when test="${fn:startsWith(cv.shopAvatar, 'http')}"><c:set var="cvImg" value="${cv.shopAvatar}"/></c:when>
                                <c:otherwise><c:set var="cvImg" value="${ctx}/${cv.shopAvatar}"/></c:otherwise>
                            </c:choose>
                            <li class="chat-item ${not empty active and active.id == cv.id ? 'active' : ''}"
                                onclick="location.href='${ctx}/pages/chat-buyer?c=${cv.id}'">
                                <img src="${cvImg}" alt="Avatar" class="avatar"
                                     onerror="this.onerror=null;this.src='${defaultAvatar}'">
                                <div class="chat-info">
                                    <h4><c:out value="${cv.shopName}"/></h4>
                                    <p><c:out value="${cv.lastMessage}"/></p>
                                </div>
                                <span class="chat-time"><fmt:formatDate value="${cv.lastMessageAt}" pattern="HH:mm"/></span>
                                <c:if test="${cv.buyerUnread > 0}">
                                    <span class="chat-unread"><c:out value="${cv.buyerUnread}"/></span>
                                </c:if>
                            </li>
                        </c:forEach>
                        <c:if test="${empty conversations}">
                            <li class="chat-empty">Chưa có hội thoại nào. Vào trang shop và bấm "Nhắn tin" để bắt đầu.</li>
                        </c:if>
                    </ul>
                </aside>

                <!-- Khung chat chính -->
                <section class="chat-main">
                    <c:choose>
                        <c:when test="${not empty active}">
                            <c:choose>
                                <c:when test="${empty active.shopAvatar}"><c:set var="activeImg" value="${defaultAvatar}"/></c:when>
                                <c:when test="${fn:startsWith(active.shopAvatar, 'http')}"><c:set var="activeImg" value="${active.shopAvatar}"/></c:when>
                                <c:otherwise><c:set var="activeImg" value="${ctx}/${active.shopAvatar}"/></c:otherwise>
                            </c:choose>

                            <div class="chat-header">
                                <div class="user-info">
                                    <img src="${activeImg}" alt="Avatar" class="avatar"
                                         onerror="this.onerror=null;this.src='${defaultAvatar}'">
                                    <div>
                                        <h3><c:out value="${active.shopName}"/></h3>
                                    </div>
                                </div>
                                <div class="chat-actions">
                                    <a class="icon-btn-ghost" href="${ctx}/pages/shop-profile?id=${active.shopId}" title="Xem gian hàng">
                                        <i class="fa-solid fa-store"></i>
                                    </a>
                                </div>
                            </div>

                            <div class="chat-messages" id="customMessages">
                                <c:forEach var="m" items="${messages}">
                                    <div class="message ${m.senderRole eq 'buyer' ? 'sent' : 'received'}">
                                        <c:if test="${m.senderRole ne 'buyer'}">
                                            <img src="${activeImg}" alt="Avatar" class="avatar-sm"
                                                 onerror="this.onerror=null;this.src='${defaultAvatar}'">
                                        </c:if>
                                        <div class="msg-bubble">
                                            <c:out value="${m.content}"/>
                                            <span class="msg-time"><fmt:formatDate value="${m.createdAt}" pattern="HH:mm"/></span>
                                        </div>
                                    </div>
                                </c:forEach>
                                <c:if test="${empty messages}">
                                    <div class="chat-empty">Chưa có tin nhắn nào. Hãy gửi lời chào đến shop!</div>
                                </c:if>
                            </div>

                            <form action="${ctx}/pages/chat-buyer" method="POST" class="chat-input-area">
                                <input type="hidden" name="action" value="send">
                                <input type="hidden" name="conversationId" value="${active.id}">
                                <input type="text" name="content" placeholder="Nhập tin nhắn cho shop..." class="chat-input"
                                       id="customMessageInput" required maxlength="2000" autocomplete="off">
                                <button type="submit" class="btn-send" aria-label="Gửi tin nhắn">
                                    <i class="fa-solid fa-paper-plane"></i>
                                </button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div class="chat-empty" style="margin:auto;">Chọn một hội thoại để bắt đầu.</div>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </div>
    </main>

    <div id="footer-placeholder"></div>
    <script>
        fetch('${ctx}/components/header.html').then(r => r.text()).then(d => { document.getElementById('header-placeholder').innerHTML = d; }).catch(e => console.error('Error loading header:', e));
        fetch('${ctx}/components/footer.html').then(r => r.text()).then(d => { document.getElementById('footer-placeholder').innerHTML = d; }).catch(e => console.error('Error loading footer:', e));

        // Cuộn xuống tin mới nhất
        var box = document.getElementById('customMessages');
        if (box) box.scrollTop = box.scrollHeight;
    </script>
    <script src="${ctx}/assets/js/popup.js"></script>
    <script src="${ctx}/assets/js/auth.js"></script>
    <script src="${ctx}/assets/js/site-shell.js"></script>
</body>
</html>
